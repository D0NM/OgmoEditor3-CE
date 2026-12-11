package util;

import js.Error;
import js.node.fs.Stats;
import haxe.ds.Either;

typedef WatchOptions =
{
	/**
	 * Indicates whether the process should continue to run as long as files are being watched. If
	 * set to `false` when using `fsevents` to watch, no more events will be emitted after `ready`,
	 * even if the process continues to run.
	 */
	?persistent:Bool,
	/**
	 * Defines paths to be ignored. Strings match exact paths, regular expressions and functions
	 * can match paths, and globs are not supported.
	 */
	?ignored:Dynamic,
	/**
	 * If set to `false` then `add`/`addDir` events are also emitted for matching paths while
	 * instantiating the watching as chokidar discovers these file paths (before the `ready` event).
	 */
	?ignoreInitial:Bool,
	/**
	 * When `false`, only the symlinks themselves will be watched for changes instead of following
	 * the link references and bubbling events through the link's path.
	 */
	?followSymlinks:Bool,
	/**
	 * The base directory from which watch `paths` are to be derived. Paths emitted with events will
	 * be relative to this.
	 */
	?cwd:String,
	/** Selects the watcher backend: auto, native, native-recursive, or polling. */
	?backend:String,
	/**
	 * If relying upon the [`fs.Stats`](http://nodejs.org/api/fs.html#fs_class_fs_stats) object that
	 * may get passed with `add`, `addDir`, and `change` events, set this to `true` to ensure it is
	 * provided even in cases where it wasn't already available from the underlying watch events.
	 */
	?alwaysStat:Bool,
	/**
	 * If set, limits how many levels of subdirectories will be traversed.
	 */
	?depth:Int,
	/** Polling interval in milliseconds when using the polling backend. */
	?pollingInterval:Int,
	/** Polling interval for binary files when using the polling backend. */
	?pollingBinaryInterval:Int,
	/**
	 *	Indicates whether to watch files that don't have read permissions if possible. If watching
	 *	fails due to `EPERM` or `EACCES` with this set to `true`, the errors will be suppressed
	 *	silently.
	 */
	?ignorePermissionErrors:Bool,
	/**
	 * Automatically filters out artifacts from atomic writes. A numeric value sets the time window
	 * in milliseconds.
	 */
	?atomic:Dynamic,
	/**
	 * Can be set to an object to adjust stability and polling timing.
	 */
	?awaitWriteFinish:Dynamic
}

extern class FSWatcher extends js.node.fs.FSWatcher
{
	public var options:WatchOptions;

	/**
	 * Constructs a new FSWatcher instance with optional WatchOptions parameter.
	 */
	public function new(?options:WatchOptions);

	/** Add files or directories for tracking. Takes an array of paths or a single path. */
	@:overload(function(path:String):Void {})
	public function add(paths:Array<String>):Void;

	/** Stop watching files or directories. Takes an array of paths or a single path. */
	@:overload(function(path:String):Void {})
	public function unwatch(paths:Array<String>):Void;

	/**
	 * Returns an object representing all the paths on the file system being watched by this
	 * `FSWatcher` instance. The object's keys are all the directories (using absolute paths unless
	 * the `cwd` option was used), and the values are arrays of the names of the items contained in
	 * each directory.
	 */
	public function getWatched(): Map<String, String>;

	/**
	 * Removes all listeners from watched files.
	 */
	public function close():Void;

	@:overload(function(event:String, listener:String->Void):FSWatcher {})
	@:overload(function(event:String, listener:String->Stats->Void):FSWatcher {})
	@:overload(function(event:String, listener:String->String->Stats->Void):FSWatcher {})
	@:overload(function(event:String, listener:String->String->Dynamic->Void):FSWatcher {})
	@:overload(function(event:String, error:js.lib.Error->Void):FSWatcher {})
	public function on(event:String, listener:Void->Void):FSWatcher;
}

// TODO - ran tests and decided not to use. Separate out into its own haxelib lib? - austin
@:jsRequire("chokidar", "default")
extern class Chokidar
{
	@:overload(function(path:String, ?options: WatchOptions):FSWatcher {})
	public static function watch(paths:Array<String>, ?options: WatchOptions):FSWatcher;
}