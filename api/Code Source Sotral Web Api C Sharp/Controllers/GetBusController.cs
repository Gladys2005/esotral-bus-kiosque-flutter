using System;
using System.Collections.Generic;
using System.Data.SqlClient;
using System.Linq;
using System.Net;
using System.Net.Http;
using System.Web.Http;
using System.Web.Mvc;

namespace SotralWebApi.Controllers
{
    public class GetBusController : ApiController
    {

        // GET api/<controller>
        public IEnumerable<string> Get()
        {
            return new string[] { "value1", "value2" };
        }

        // GET api/<controller>/5
        public string Get(int id)
        {
            return "value";
        }

        public class BusList
        {
            public string id { get; set; }
            public string id_bus { get; set; }
            public string immatriculation { get; set; }
            public string type_bus_id { get; set; }
            public string marque { get; set; }
            public string modele { get; set; }

        }


        // POST api/<controller>
        public JsonResult Post(string bus_id, [FromBody]string value)
        {
            string[] result = new string[3];
            var BusList = new List<BusList>();

            string connString = System.Configuration.ConfigurationManager.ConnectionStrings["SegmentationConnection"].ConnectionString;

            try
            {
                using (SqlConnection conn = new SqlConnection(connString))
                {
                    conn.Open();
                    SqlCommand cmd = conn.CreateCommand();
                    cmd.CommandText = " select k.id,id_bus, immatriculation,mo.libelle as modele,ma.libelle as marque,q.libelle as libelle from bus k left outer join type_bus q on k.type_bus_id=q.id inner join marque ma on k.marque=ma.id inner join modele mo on k.modele=mo.id where k.id='" + bus_id + "' ORDER BY id ASC";
                    cmd.CommandType = System.Data.CommandType.Text;
                    cmd.CommandTimeout = 0;
                    SqlDataReader rd = cmd.ExecuteReader();
                    if (!rd.HasRows)
                    {
                    }
                    else
                    {
                        while (rd.Read())
                        {
                            BusList.Add(new BusList { id = rd["id"].ToString().Trim(), 
                                id_bus = rd["id_bus"].ToString().Trim(), 
                                immatriculation = rd["immatriculation"].ToString().Trim(), 
                                type_bus_id = rd["libelle"].ToString().Trim() ,
                               modele = rd["modele"].ToString().Trim(),
                               marque = rd["marque"].ToString().Trim()

                            });
                        }
                    }
                    conn.Close();
                }
            }
            catch (Exception ex)
            {
                result[0] = "Erreur rencontrée lors de la lecture des données";
                result[1] = ex.ToString();
            }

            return new JsonResult()
            {
                Data = BusList,
                JsonRequestBehavior = JsonRequestBehavior.AllowGet
            };

        }

        // PUT api/<controller>/5
        public void Put(int id, [FromBody]string value)
        {
        }

        // DELETE api/<controller>/5
        public void Delete(int id)
        {
        }
    }
}