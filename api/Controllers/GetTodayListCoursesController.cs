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
    public class GetTodayListCoursesController : ApiController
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

        public class CourseInfo
        {
            public string id { get; set; }
            public string mission_bus_detail_id { get; set; }
            public string numero_course { get; set; }
            public string heure_debut { get; set; }
            public string heure_fin { get; set; }
            public string point_Dep { get; set; }
            public string point_Arr { get; set; }
            public string suspendue { get; set; }
            public string annulation { get; set; }

        }

        // POST api/<controller>
        public JsonResult Post(string mission_detail_id, [FromBody]string value)
        {
            string[] result = new string[3];
            var CourseInfo = new List<CourseInfo>();

            string connString = System.Configuration.ConfigurationManager.ConnectionStrings["SegmentationConnection"].ConnectionString;

            try
            {
                using (SqlConnection conn = new SqlConnection(connString))
                {
                    conn.Open();
                    SqlCommand cmd = conn.CreateCommand();
                    cmd.CommandText = "select c.id, mission_details_id, numero_course, FORMAT(c.dateheure_debut, 'yyyyMMddHHmmss') as dateheure_debut, FORMAT(c.dateheure_fin, 'yyyyMMddHHmmss') as dateheure_fin, point_id_Dep, point_id_Arr,FORMAT(c.suspendue, 'yyyyMMddHHmmss') as suspendue,FORMAT(c.annulation, 'yyyyMMddHHmmss') as annulation from courses c inner join Missions_details md on c.mission_details_id=md.id inner join users u on md.id_conducteur = u.id inner join users co on md.id_controleur = co.id inner join users bi on md.id_billetiste = bi.id where mission_details_id='" + mission_detail_id + "' and year(c.dateheure_debut)=year(getutcdate()) and month(c.dateheure_debut)=month(getutcdate()) and day(c.dateheure_debut)=day(getutcdate()) order by id asc";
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
                            CourseInfo.Add(new CourseInfo { id = rd["id"].ToString().Trim(), 
                                mission_bus_detail_id = rd["mission_details_id"].ToString().Trim(), 
                                numero_course = rd["numero_course"].ToString().Trim(), 
                                heure_debut = rd["dateheure_debut"].ToString().Trim(), 
                                heure_fin = rd["dateheure_fin"].ToString().Trim(), 
                                point_Dep = rd["point_id_Dep"].ToString().Trim(), 
                                point_Arr = rd["point_id_Arr"].ToString().Trim(), 
                                suspendue = rd["suspendue"].ToString().Trim(), 
                                annulation = rd["annulation"].ToString().Trim() ,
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
                Data = CourseInfo,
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