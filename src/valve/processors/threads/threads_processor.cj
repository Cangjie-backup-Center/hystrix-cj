package valve.processors.threads

from std import collection.*
from std import sync.*
from std import time.*
from std import random.Random
import valve.exception.BlockException
import valve.standard.ProcessorInterface
import valve.statistics.Storage

public class ThreadsProcessor <: ProcessorInterface {
    public static const THREADS_RULE_KEY = "threads_rule"
    private static let _mtx = ReentrantMutex()
    private static var _processor: ThreadsProcessor = ThreadsProcessor()

    private init() {
    }
    public static func instance(): ThreadsProcessor {
        return _processor
    }

    public func begin(storage:Storage, abstractRule: AbstractRule): Unit {
        var resourceCounter:AtomicInt64 = storage.getResourceSimpleIntCounter()
        resourceCounter.fetchAdd(1)
    }

    public func execute(storage:Storage, abstractRule: AbstractRule): Unit {
        if(!abstractRule.mainSwitch){
            throw BlockException("The main switch is off")
        }
        var rule: Option<ThreadsRule> = abstractRule as ThreadsRule
        var threadsRule: ThreadsRule = rule.getOrThrow()
        var resourceCounter: AtomicInt64 = storage.getResourceSimpleIntCounter()
        
        var maxThreads: Int64 = threadsRule.maxThreads.getOrThrow()
        
        if (resourceCounter.load() > maxThreads) { 
            throw BlockException("Maximum number of threads limit")
        }
    }

    public func fail(storage:Storage,abstractRule: AbstractRule,e:Exception):Unit{

    }
    public func recovery(storage:Storage): Unit {
        var resourceCounter:AtomicInt64 = storage.getResourceSimpleIntCounter()
        resourceCounter.fetchSub(1)

        println("thread count: ${resourceCounter.load()}")
    }
}
