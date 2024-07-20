package valve.standard

import valve.statistics.Storage

/**
所有规则执行器的接口
*/
public interface ProcessorInterface{
    func begin(storage:Storage, abstractRule: AbstractRule) :Unit

    func execute(storage:Storage,rule: AbstractRule) :Unit

    func fail(storage:Storage, abstractRule: AbstractRule,e:Exception):Unit

    func recovery(storage:Storage) :Unit

    static func instance():ProcessorInterface
}