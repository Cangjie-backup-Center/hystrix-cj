package valve.standard

import valve.constants.DefaultConstants

/**
所有规则类的父类
*/
public abstract class AbstractRule {
    protected var _resource: String   //资源名称
    protected var _ruleKey: String    //规则key
    protected var _mainSwitch: Bool    //总阀门，这个为true时继续判断限流规则，为false时直接阻断

    public init(){
        _resource= DefaultConstants.DEFAULT_RESOURCE_NAME
        _ruleKey = DefaultConstants.DEFAULT_RULE_KEY
        _mainSwitch = true
    }
    public mut prop resource:String{
        get() {
            return _resource
        }

        set(value) {
            this._resource = value
        }
    }
    public mut prop ruleKey:String{
        get() {
            return _ruleKey
        }

        set(value) {
            this._ruleKey = value
        }
    }
    public mut prop mainSwitch:Bool{
        get() {
            return _mainSwitch
        }

        set(value) {
            this._mainSwitch = value
        }
    }
    public open func toString():String{
        return "{resource:\"${_resource}\", mainSwitch:${_mainSwitch}}"
    }
}
