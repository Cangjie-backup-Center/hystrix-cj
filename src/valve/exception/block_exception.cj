package valve.exception

/**
熔断异常
*/
public open class BlockException <: Exception {
    public init() {

    }
    public init(message:String) {
        super(message)
    }
    
}