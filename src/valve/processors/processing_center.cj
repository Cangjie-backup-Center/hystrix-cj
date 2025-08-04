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

package hystrix_cj.valve.processors

import std.collection.*
import std.sync.*
import std.io.{OutputStream, ByteBuffer, BufferedOutputStream}
import std.env.*
import hystrix_cj.valve.log.Logger
import hystrix_cj.valve.standard.AbstractRule
import hystrix_cj.valve.standard.ProcessorInterface
import hystrix_cj.valve.statistics.Storage
import hystrix_cj.valve.exception.BlockException

/**
   执行限流熔断规则的调度类
 */
public class ProcessingCenter {
    let logger:Logger = Logger.getLogger()
    private var _resource: String
    private var _ruleProcessorList: ArrayList<RuleProcessor> = ArrayList<RuleProcessor>()
    //private var _storageMap: HashMap<String, Storage> = HashMap<String, Storage>()
    private static let mtx = Mutex()

    private init(resource: String, ruleList: Option<ArrayList<AbstractRule>>) {
        this._resource = resource
        if (ruleList.isSome()) {
            for (rule in ruleList.getOrThrow()) {
                //规则和Processor通过ruleKey关联，此处通过传进来的规则获取所有对应的Processor
                var processor = ProcessingManager.ruleProcessorMapping(rule.ruleKey)
                if (processor.isSome()) {
                    var storage = Storage(resource, rule.ruleKey)
                    var ruleProcessor: RuleProcessor = RuleProcessor(rule, processor.getOrThrow(), storage)
                    _ruleProcessorList.add(ruleProcessor)
                }
            }
        }
    }

    public static func instance(resource: String, ruleList: Option<ArrayList<AbstractRule>>): Option<ProcessingCenter> {
        synchronized(mtx) {
            var processingCenter: ProcessingCenter = ProcessingCenter(resource, ruleList)
            if (processingCenter._ruleProcessorList.size > 0) {
                return Some(processingCenter)
            } else {
                return None
            }
        }
    }

    /**
     * 执行所有Processor中的计数器
     */
    public func begin(): Unit {
        for (ruleProcessor in _ruleProcessorList) {
            try {
                synchronized(mtx) {
                    ruleProcessor.getProcessor().begin(ruleProcessor.getStorage(), ruleProcessor.getRule())
                }
            } catch (e: Exception) {
                logger.error("restrictor processing error")
            }
        }
    }

    /**
     * 执行所有Processor中的限流判断
     */
    public func execute(): Unit {
        for (ruleProcessor in _ruleProcessorList) {
            synchronized(mtx) {
                ruleProcessor.getProcessor().execute(ruleProcessor.getStorage(), ruleProcessor.getRule())
            }
        }
    }
    /**
       执行异常数统计
     */
    public func fail(e: Exception): Unit {
        for (ruleProcessor in _ruleProcessorList) {
            try {
                synchronized(mtx) {
                    ruleProcessor.getProcessor().fail(ruleProcessor.getStorage(), ruleProcessor.getRule(), e)
                }
            } catch (e: Exception) {
                logger.error("restrictor processing error")
            }
        }
    }
    /**
     * 回收计数器 使用变量统计的规则需要在结束时做减法操作，使用滑动窗口方式计数的一般不用
     */
    public func end(): Unit {
        for (ruleProcessor in _ruleProcessorList) {
            try {
                synchronized(mtx) {
                    ruleProcessor.getProcessor().recovery(ruleProcessor.getStorage())
                }
            } catch (e: Exception) {
                logger.error("restrictor processing error")
            }
        }
    }
}

class RuleProcessor {
    private var _key: String
    private var _rule: AbstractRule
    private var _processor: ProcessorInterface
    private var _storage: Storage

    init(rule: AbstractRule, processor: ProcessorInterface, storage: Storage) {
        this._rule = rule
        this._processor = processor
        this._key = rule.ruleKey
        this._storage = storage
    }

    public func getRule(): AbstractRule {
        return this._rule
    }
    public func getProcessor(): ProcessorInterface {
        return this._processor
    }
    public func getKey(): String {
        return this._key
    }
    public func getStorage(): Storage {
        return this._storage
    }
}
