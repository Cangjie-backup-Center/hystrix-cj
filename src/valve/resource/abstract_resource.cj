package valve.resource

from std import collection.*

public abstract class AbstractResource <:Equatable<AbstractResource> {
    private var resourceName: String

    public init(paramResourceName:String ){
        this.resourceName = paramResourceName
    }

    public open operator func ==(that: AbstractResource): Bool{
        if(this.resourceName == that.resourceName){
            return true
        }else{
            return false
        }
        
    }

    public open operator func !=(that: AbstractResource): Bool{
        if(this.resourceName != that.resourceName){
            return true
        }else{
            return false
        }
    }
}