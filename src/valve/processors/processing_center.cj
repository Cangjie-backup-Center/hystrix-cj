package valve.processors

from std import collection.*
from std import sync.*
from std import log.*
import valve.standard.AbstractRule
import valve.standard.ProcessorInterface
import valve.statistics.Storage
import valve.exception.BlockException

/**
   执行限流熔断规则的调度类
 */
public class ProcessingCenter {
    private let logger: SimpleLogger = SimpleLogger()
    private var _resource: String
    private var _ruleProcessorList: ArrayList<RuleProcessor> = ArrayList<RuleProcessor>()
    //private var _storageMap: HashMap<String, Storage> = HashMap<String, Storage>()
    private static let mtx = ReentrantMutex()

    private init(resource: String, ruleList: Option<ArrayList<AbstractRule>>) {
        this._resource = resource
        if (ruleList.isSome()) {
            for (rule in ruleList.getOrThrow()) {
                //规则和Processor通过ruleKey关联，此处通过传进来的规则获取所有对应的Processor
                var processor = ProcessingManager.ruleProcessorMapping(rule.ruleKey)
                if (processor.isSome()) {
                    var storage = Storage(resource, rule.ruleKey)
                    var ruleProcessor: RuleProcessor = RuleProcessor(rule, processor.getOrThrow(), storage)
                    _ruleProcessorList.append(ruleProcessor)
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
