import sys,runpy
def guard(event,args):
 if event.startswith(('socket.','subprocess.','os.system','os.spawn','os.startfile')): raise PermissionError("Offline test")
sys.addaudithook(guard)
sys.argv=sys.argv[1:]
runpy.run_path(sys.argv[0],run_name='__main__')
