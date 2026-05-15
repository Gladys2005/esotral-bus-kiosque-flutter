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
    public class GetListCourseByPuceInDatesController : ApiController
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

        public class CourseListInfo
        {
            public string id { get; set; }
            public string heure_debut { get; set; }
            public string heure_fin { get; set; }
            public string nom_point_Dep { get; set; }
            public string nom_point_Arr { get; set; }
            public string type_ticket_id { get; set; }
            public string type_scan_id { get; set; }
        }


        // POST api/<controller>
        public JsonResult Post(string client_id,string date_debut, string date_fin, [FromBody]string value)
        {
            string[] result = new string[3];
            var CourseListInfo = new List<CourseListInfo>();

            string connString = System.Configuration.ConfigurationManager.ConnectionStrings["SegmentationConnection"].ConnectionString;

            try
            {
                using (SqlConnection conn = new SqlConnection(connString))
                {
                    conn.Open();
                    SqlCommand cmd = conn.CreateCommand();
                    cmd.CommandText = "select c.id as id, FORMAT(dateheure_debut, 'yyyyMMddHHmmss') as heure_debut,FORMAT(dateheure_fin, 'yyyyMMddHHmmss') as heure_fin ,FORMAT(S.dateheure_scan, 'yyyyMMddHHmmss') as heure_scan , p.nom_point as nom_point_Dep, pt.nom_point as nom_point_Arr, type_ticket_id, type_scan_id from  courses c inner join points p on c.point_id_Dep=p.id inner join points pt on c.point_id_Arr=pt.id  join Ticket T ON T.course_id = C.id join Vente_Ticket V ON (V.id = T.vente_ticket_id AND V.client_puce_id ='" + client_id + "' and type_ticket_id=2) JOIN Scan_ticket S ON (S.ticket_id = T.id AND S.type_scan_id = 1) WHERE S.dateheure_scan between '" + date_debut + " 00:00:00' and '" + date_fin + " 23:59:59'";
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
                            CourseListInfo.Add(new CourseListInfo
                            {
                                id = rd["id"].ToString().Trim(),
                                heure_debut = rd["heure_debut"].ToString().Trim(),
                                heure_fin = rd["heure_fin"].ToString().Trim(),
                                nom_point_Dep = rd["nom_point_Dep"].ToString().Trim(),
                                nom_point_Arr = rd["nom_point_Arr"].ToString().Trim(),
                                type_ticket_id = rd["type_ticket_id"].ToString().Trim(),
                                type_scan_id = rd["type_scan_id"].ToString().Trim()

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
                Data = CourseListInfo,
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