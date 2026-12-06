# coding: utf-8
"""Run inside CODESYS: Tools > Scripting > Execute Script File.
Requires the V2 project and built-in simulation only. Writes ordinary inputs,
never forces outputs, restores defaults and leaves the motor stopped.
"""
from scriptengine import *
import json, traceback, os
REPO=os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
report=[]
oa=None
P='ConveyorV2.'
C=P+'Core.'
def progress():
    with open(os.path.join(REPO,'tests','simulation-progress.json'),'w') as handle:
        handle.write(json.dumps(report,indent=2))
def write(values):
    for key,value in values.items():
        oa.set_prepared_value(P+key,str(value).upper() if isinstance(value,bool) else str(value))
    oa.write_prepared_values()
    system.delay(300) # Exceed the default 200 ms online monitoring refresh interval.
def read(name):return oa.read_value(C+name).strip().split('#')[-1]
def number(name):return int(read(name))
def true(name):return read(name).upper()=='TRUE'
def check(label,condition,detail=''):
    report.append({'test':label,'pass':bool(condition),'detail':detail})
    progress()
    if not condition: raise AssertionError(label+' '+detail)
def pulse(name):
    write({name:True});write({name:False})
def clean(reset_counts=True):
    write(dict((x,False) for x in ['StartPB','StopPB','FaultResetPB','ResetCountPB','EntrySensor','HeightSensor','SortSensor','ExitSensor','ActuatorDone']))
    pulse('StopPB')
    write({'TransitLimit':'T#60s','JamLimit':'T#5s','ActionDuration':'T#1500ms','ActionLimit':'T#4s','SimulateActuator':True})
    pulse('FaultResetPB')
    if reset_counts:pulse('ResetCountPB')
def enter(high):
    write({'HeightSensor':high});pulse('EntrySensor')
def sort_and_exit(high):
    write({'SortSensor':True})
    values=oa.read_values([C+'SortHigh',C+'SortLow',C+'FaultCode',C+'ActionActive'])
    high_on=values[0].split('#')[-1].upper()=='TRUE'
    low_on=values[1].split('#')[-1].upper()=='TRUE'
    check('Correct route selected: '+('high' if high else 'low'),high_on==high and low_on!=high,repr(values))
    write({'SortSensor':False});system.delay(1700)
    check('Stroke ends and outputs turn off',not true('ActionActive') and not true('SortHigh') and not true('SortLow'))
    pulse('ExitSensor')
def fault(label,code):
    check(label,number('FaultCode')==code,'actual='+read('FaultCode'))
    check('Fault stops motor and both routes',not true('MotorRun') and not true('SortHigh') and not true('SortLow'))
try:
    project=projects.primary
    app=project.find('Application',True)[0]
    device=project.find('Device',True)[0]
    device.set_simulation_mode(True)
    oa=online.create_online_application(app)
    if not oa.is_logged_in:oa.login(OnlineChangeOption.Try,True)
    if oa.application_state!=ApplicationState.run:oa.start()
    system.delay(400)
    clean()
    check('Initial state stopped, empty and balanced',not true('MotorRun') and number('InFlight')==0 and true('BalanceOK'))
    pulse('StartPB');check('Start seal-in',true('MotorRun'))
    pulse('StopPB');check('Stop command',not true('MotorRun'))
    pulse('StartPB')
    write({'HeightSensor':True,'EntrySensor':True})
    system.delay(300)
    check('Held entry counts only once',number('EntryCount')==1 and number('HighCount')==1)
    write({'EntrySensor':False,'HeightSensor':False})
    sort_and_exit(True)
    check('Successful discharge accounting',number('ExitCount')==1 and number('InFlight')==0 and true('BalanceOK'))
    enter(False);sort_and_exit(False)
    check('Low-box count and total',number('EntryCount')==2 and number('LowCount')==1 and number('ExitCount')==2)

    clean();pulse('StartPB')
    for high in [True,False,True]:enter(high)
    check('Three boxes tracked concurrently',number('InFlight')==3)
    pulse('ResetCountPB')
    check('Count reset blocked while running/nonempty',number('EntryCount')==3)
    for high in [True,False,True]:sort_and_exit(high)
    check('Mixed FIFO discharge preserves category and balance',number('ExitCount')==3 and number('InFlight')==0 and true('BalanceOK'))
    # More than one full ring demonstrates head/tail wraparound.
    for i in range(10):enter(i%2==0);sort_and_exit(i%2==0)
    check('Ring buffer wraparound',number('EntryCount')==13 and number('ExitCount')==13 and true('BalanceOK'))

    clean();pulse('StartPB')
    for i in range(8):enter(i%2==0)
    check('Eight-box capacity',number('InFlight')==8 and number('EntryCount')==8)
    enter(False);fault('Ninth box rejected with queue-full alarm',11)
    check('Overflow does not change admission count',number('EntryCount')==8)
    pulse('StartPB');check('Start blocked by latched fault',not true('MotorRun'))
    write({'EntrySensor':True});pulse('FaultResetPB')
    check('Reset blocked with active entry sensor',number('FaultCode')==11)
    write({'EntrySensor':False});pulse('FaultResetPB')
    check('Reset aborts queued boxes exactly once',number('AbortedCount')==8 and number('InFlight')==0 and number('FaultCode')==0 and true('BalanceOK'))
    pulse('FaultResetPB');check('Repeated reset cannot double count aborts',number('AbortedCount')==8)
    check('Reset does not restart motor',not true('MotorRun'))

    clean();pulse('StartPB');pulse('ExitSensor');fault('Unsolicited exit alarm',7)
    clean();pulse('StartPB');enter(False);pulse('ExitSensor');fault('Exit before sorting alarm',7)
    clean();pulse('StartPB');pulse('SortSensor');fault('Unsolicited sort alarm',6)
    clean();write({'ActionDuration':'T#2s','ActionLimit':'T#3s'});pulse('StartPB');enter(True);enter(False)
    pulse('SortSensor');pulse('SortSensor');fault('Second sort event during active stroke',6)

    clean();write({'SimulateActuator':False,'ActionDuration':'T#100ms','ActionLimit':'T#400ms'})
    pulse('StartPB');enter(True);pulse('SortSensor');system.delay(550);fault('Missing actuator feedback timeout',5)
    clean();write({'SimulateActuator':False,'ActionDuration':'T#500ms','ActionLimit':'T#2s'})
    pulse('StartPB');enter(True);pulse('SortSensor');pulse('ActuatorDone');system.delay(600);pulse('ExitSensor')
    check('Manual feedback completion',number('FaultCode')==0 and number('ExitCount')==1 and true('BalanceOK'))
    clean();pulse('StartPB');enter(True);write({'ActuatorDone':True});pulse('SortSensor');fault('Stuck feedback prevents a new stroke',6)

    for sensor,code in [('EntrySensor',2),('SortSensor',3),('ExitSensor',4)]:
        clean();write({'JamLimit':'T#200ms'});write({sensor:True});system.delay(350)
        fault(sensor+' sustained blockage',code)

    clean();write({'TransitLimit':'T#1s'});pulse('StartPB');enter(True);pulse('StopPB');system.delay(1200)
    fault('Transit timer continues while motor is stopped',1)
    event_count=number('AlarmEvents')
    write({'JamLimit':'T#200ms','EntrySensor':True});system.delay(350)
    check('First cause retained despite later blockage',number('FaultCode')==1 and number('AlarmEvents')==event_count)
    check('Alarm history records first cause',number('HistoryCode[1]')==1)

    clean();write({'ActionDuration':'T#2s','ActionLimit':'T#3s'});pulse('StartPB');enter(False);pulse('SortSensor');pulse('StopPB')
    fault('Stop during stroke requires recovery',9)
    clean();pulse('StartPB');enter(False);pulse('StopPB');pulse('SortSensor');fault('Sensor movement while stopped',10)
    clean();write({'ActionDuration':'T#2s','ActionLimit':'T#1s'});system.delay(200);fault('Invalid parameter combination alarm',8)
    clean();write({'TransitLimit':'T#60s','JamLimit':'T#10s','ActionDuration':'T#500ms','ActionLimit':'T#2s'})
    check('Final state safe and empty',not true('MotorRun') and number('InFlight')==0 and number('FaultCode')==0 and number('EntryCount')==0 and true('BalanceOK'))
    report.append({'summary':'ALL TESTS PASSED','checks':len(report)})
except:
    report.append({'error':traceback.format_exc()})
    if oa:
        try:write({'StopPB':True});write({'StopPB':False})
        except:pass
finally:
    progress()
    with open(os.path.join(REPO,'tests','simulation-results.json'),'w') as handle:
        handle.write(json.dumps(report,indent=2))
