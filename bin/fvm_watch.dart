import 'dart:io';
import 'dart:async';

void main(List<String> args) async {
  // Check for custom flags
  final isRestart = args.contains('--restart');
  final flutterArgs = args.where((arg) => arg != '--restart').toList();

  // Detect if the project uses FVM
  final hasFvm = File('.fvmrc').existsSync() || 
                 File('.fvm/fvm_config.json').existsSync();
                 
  final command = hasFvm ? 'fvm' : 'flutter';
  final commandArgs = hasFvm ? ['flutter', 'run', ...flutterArgs] : ['run', ...flutterArgs];

  print('🚀 Starting Flutter with Auto-${isRestart ? 'Restart' : 'Reload'}...');
  if (hasFvm) {
    print('✅ FVM configuration detected. Using project-specific Flutter version.');
  } else {
    print('ℹ️ No FVM configuration found. Using global Flutter version.');
  }

  // Start the flutter run process
  final process = await Process.start(
    command,
    commandArgs,
    runInShell: true,
  );

  // Pipe output to the console preserving ANSI colors
  process.stdout.listen(stdout.add);
  process.stderr.listen(stderr.add);

  // Allow manual terminal input to be forwarded to the flutter process
  try {
    stdin.listen(process.stdin.add);
  } catch (e) {
    print('Note: Standard input forwarding not available.');
  }

  // Watch for file changes in the 'lib' directory
  final libDir = Directory('lib');
  if (!libDir.existsSync()) {
    print('❌ Could not find "lib" directory. Please run this script from the root of a Flutter project.');
    exit(1);
  }

  Timer? debounceTimer;

  void triggerUpdate() {
    if (debounceTimer?.isActive ?? false) {
      debounceTimer!.cancel();
    }
    
    debounceTimer = Timer(const Duration(milliseconds: 500), () {
      if (isRestart) {
        print('\n✨ [Auto-Restart] File change detected! Triggering Hot Restart...');
        process.stdin.write('R'); // Send 'R' for Hot Restart
      } else {
        print('\n✨ [Auto-Reload] File change detected! Triggering Hot Reload...');
        process.stdin.write('r'); // Send 'r' for Hot Reload
      }
    });
  }

  // Watch the directory for file saves
  libDir.watch(recursive: true).listen((event) {
    if (event.path.endsWith('.dart')) {
      triggerUpdate();
    }
  });

  // Handle process exit
  final exitCode = await process.exitCode;
  print('🛑 Flutter process exited with code $exitCode');
  exit(exitCode);
}
