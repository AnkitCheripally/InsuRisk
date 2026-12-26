
package jerseySTMS;

import java.util.List;

import javax.ws.rs.GET;
import javax.ws.rs.Path;
import javax.ws.rs.PathParam;
import javax.ws.rs.Produces;
import javax.ws.rs.core.MediaType;
import javax.ws.rs.core.Response;

import Customer.Customer;
import DatabaseManager.DatabaseManager;
import InsurancePolicy.InsurancePolicy;

/** Example resource class hosted at the URI path "/myresource"
 */
@Path("/myresource")
public class MyResource {
	  /** Method processing HTTP GET requests, producing "text/plain" MIME media
     * type.
     * @return String that will be send back as a response of type "text/plain".
     */
	DatabaseManager dao = new DatabaseManager();
    @GET 
    @Produces(MediaType.APPLICATION_JSON)
    public List<Customer> getAllCustomers(){
    	return dao.getAllCustomers();
    }

//    @GET 
//    @Path("{id}")
//    @Produces(MediaType.APPLICATION_JSON)
//    public Response getPolicyById(@PathParam("id") int id) {
//    	InsurancePolicy s = dao.getPolicyById(id);
//    	if(s!=null) {
//    		return Response.ok(s,MediaType.APPLICATION_JSON).build();
//    	}else {
//    		return Response.status(Response.Status.NOT_FOUND).build();
//    	}
//    }

}
