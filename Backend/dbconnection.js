const mongoose=require('mongoose')
const connectdb=async()=>{
    try{
        const connect =await mongoose.connect('mongodb://127.0.0.1:27017/school')
        console.log("database connection established")
}
    catch(err){
        console.log(err)
    }
}
module.exports=connectdb;