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
    public class GetRemainingTicketNumberController : ApiController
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

        public class RemainingTicketInfo
        {
            public string type_ligne_id { get; set; }
            public string libelle_type_ligne { get; set; }
            public string nbre { get; set; }

        }

        // POST api/<controller>
        public JsonResult Post(string client_id, [FromBody]string value)
        {
            string[] result = new string[3];
            var RemainingTicketInfo = new List<RemainingTicketInfo>();

            string connString = System.Configuration.ConfigurationManager.ConnectionStrings["SegmentationConnection"].ConnectionString;

            try
            {
                using (SqlConnection conn = new SqlConnection(connString))
                {
                    conn.Open();
                    SqlCommand cmd = conn.CreateCommand();
                    cmd.CommandText = "select count(*) as nbre from Vente_Ticket v inner join ticket t on t.vente_ticket_id=v.id where v.client_puce_id='" + client_id + "' and type_ligne_id=1 and type_ticket_id=2 and t.course_id=0";
                    cmd.CommandType = System.Data.CommandType.Text;
                    cmd.CommandTimeout = 0;
                    SqlDataReader rd = cmd.ExecuteReader();
                    if (!rd.HasRows)
                    {
                        //StatusList.Add(new Status { StatusCode = "300", StatusMessage = "Informations incorrectes" });
                    }
                    else
                    {

                        while (rd.Read())
                        {
                            RemainingTicketInfo.Add(new RemainingTicketInfo { type_ligne_id = "1", libelle_type_ligne = "ordinaire", nbre = rd["nbre"].ToString().Trim() });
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

            try
            {
                using (SqlConnection conn = new SqlConnection(connString))
                {
                    conn.Open();
                    SqlCommand cmd = conn.CreateCommand();
                    cmd.CommandText = "select count(*) as nbre from Vente_Ticket v inner join ticket t on t.vente_ticket_id=v.id where v.client_puce_id='" + client_id + "' and type_ligne_id=2 and type_ticket_id=2 and t.course_id=0";
                    cmd.CommandType = System.Data.CommandType.Text;
                    cmd.CommandTimeout = 0;
                    SqlDataReader rd = cmd.ExecuteReader();
                    if (!rd.HasRows)
                    {
                        //StatusList.Add(new Status { StatusCode = "300", StatusMessage = "Informations incorrectes" });
                    }
                    else
                    {

                        while (rd.Read())
                        {
                            RemainingTicketInfo.Add(new RemainingTicketInfo { type_ligne_id = "2", libelle_type_ligne = "estudiantine", nbre = rd["nbre"].ToString().Trim() });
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
                Data = RemainingTicketInfo,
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