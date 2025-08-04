/**
 * Copyright 2024 Beijing Baolande Software Corporation
 *
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *    http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 *
 * Runtime Library Exception to the Apache 2.0 License:
 *
 * As an exception, if you use this Software to compile your source code and
 * portions of this Software are embedded into the binary product as a result,
 * you may redistribute such product without providing attribution as would
 * otherwise be required by Sections 4(a), 4(b) and 4(d) of the License.
 */
 
package hystrix_cj.valve.processors.threads

import std.collection.*
import std.sync.*
import std.time.*
import std.random.Random
import hystrix_cj.valve.standard.*
import hystrix_cj.valve.exception.BlockException
import hystrix_cj.valve.standard.ProcessorInterface
import hystrix_cj.valve.statistics.Storage

public class ThreadsProcessor <: ProcessorInterface {
    public static const THREADS_RULE_KEY = "threads_rule"
    //private static let _mtx = ReentrantMutex()
    private static var _processor: ThreadsProcessor = ThreadsProcessor()

    private init() {
    }
    public static func instance(): ThreadsProcessor {
        return _processor
    }

    public func begin(storage:Storage, abstractRule: AbstractRule): Unit {
        var resourceCounter:AtomicInt64 = storage.getResourceSimpleIntCounter()
        resourceCounter.fetchAdd(1)
        println("begin:"+resourceCounter.load().toString())
    }

    public func execute(storage:Storage, abstractRule: AbstractRule): Unit {
        if(!abstractRule.mainSwitch){
            throw BlockException("The main switch is off")
        }
        var rule: Option<ThreadsRule> = abstractRule as ThreadsRule
        var threadsRule: ThreadsRule = rule.getOrThrow()
        var resourceCounter: AtomicInt64 = storage.getResourceSimpleIntCounter()
        
        var maxThreads: Int64 = threadsRule.maxThreads.getOrThrow()
        println("execute:"+resourceCounter.load().toString())
        if (resourceCounter.load() > maxThreads) { 
            throw BlockException("Maximum number of threads limit")
        }
    }

    public func fail(storage:Storage,abstractRule: AbstractRule,e:Exception):Unit{

    }
    public func recovery(storage:Storage): Unit {
        var resourceCounter:AtomicInt64 = storage.getResourceSimpleIntCounter()
        resourceCounter.fetchSub(1)
        println("recovery:"+resourceCounter.load().toString())
        println("thread count: ${resourceCounter.load()}")
    }
}
