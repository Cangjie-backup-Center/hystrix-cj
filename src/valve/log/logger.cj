package hystrix_cj.valve.log

import stdx.log.*
import stdx.logger.*
/**
日志集中处理
*/
public open class Logger{
    private static let logger = getGlobalLogger()
    private static let ins:Logger = Logger()
    private static const prefix:String="hystrix_cj :"

    private init(){

    }
    public static func getLogger():Logger{
        return ins
    }

    public func debug(message:String):Unit{
        logger.debug(prefix+message)
    }

    public func info(message:String):Unit{
        logger.info(prefix+message)
    }

    public func error(message:String):Unit{
        logger.error(prefix+message)
    }
    
    public func warn(message:String):Unit{
        logger.warn(prefix+message)
    }
}