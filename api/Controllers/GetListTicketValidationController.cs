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
    public class GetListTicketValidationController : ApiController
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

        public class TicketValidationInfo
        {

            public string id { get; set; }
            public string dateheure_scan { get; set; }
            public string code_qr { get; set; }
            public string tag_id { get; set; }
            public string numero_phone { get; set; }
            public string numero_puce { get; set; }
            public string nom { get; set; }
            public string prenoms { get; set; }

        }

        // POST api/<controller>
        public JsonResult Post(string course_id, string agent_id, string mission_detail_id,  [FromBody]string value)
        {
            string[] result = new string[3];
            var TicketValidationInfo = new List<TicketValidationInfo>();

            string connString = System.Configuration.ConfigurationManager.ConnectionStrings["SegmentationConnection"].ConnectionString;

            try
            {                
                using (SqlConnection conn = new SqlConnection(connString))
                {

                    if (course_id == null)
                    {
                        conn.Open();
                        SqlCommand cmd = conn.CreateCommand();
                        cmd.CommandText = "select s.id as id,t.code_qr as code_qr, FORMAT(s.dateheure_scan, 'yyyyMMddHHmmss') as dateheure_scan, t.id as ticket_id,u.puce as numero_puce,u.nom as nom, u.prenoms as prenoms,p.numero_phone as numero_phone,p.tag_id_puce as tag_id from Scan_Ticket s inner join Ticket t on s.ticket_id=t.id inner join Vente_Ticket v on t.vente_ticket_id=v.id inner join users u on v.client_puce_id=u.id inner join Courses c on t.course_id = c.id left join Puces_NFC p on u.puce=numero_puce where s.type_scan_id=1 and s.agent_scan_id='" + agent_id + "' and c.mission_details_id='" + mission_detail_id + "' ";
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
                                TicketValidationInfo.Add(new TicketValidationInfo
                                {
                                    id = rd["id"].ToString().Trim(),
                                    dateheure_scan = rd["dateheure_scan"].ToString().Trim(),
                                    code_qr = rd["code_qr"].ToString().Trim(),
                                    tag_id = rd["tag_id"].ToString().Trim(),
                                    numero_phone = rd["numero_phone"].ToString().Trim(),
                                    numero_puce = rd["numero_puce"].ToString().Trim(),
                                    nom = rd["nom"].ToString().Trim(),
                                    prenoms = rd["prenoms"].ToString().Trim(),

                                });

                            }
                            conn.Close();

                        }
                    }
                    else

                    {
                        conn.Open();
                        SqlCommand cmd = conn.CreateCommand();
                        cmd.CommandText = "select s.id as id,t.code_qr as code_qr, FORMAT(s.dateheure_scan, 'yyyyMMddHHmmss') as dateheure_scan, t.id as ticket_id,u.puce as numero_puce,u.nom as nom, u.prenoms as prenoms,p.numero_phone as numero_phone,p.tag_id_puce as tag_id from Scan_Ticket s inner join Ticket t on s.ticket_id=t.id inner join Vente_Ticket v on t.vente_ticket_id=v.id inner join users u on v.client_puce_id=u.id left join Puces_NFC p on u.puce=numero_puce where s.type_scan_id=1 and s.agent_scan_id='"+agent_id+"' and t.course_id='"+course_id+"'";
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
                                TicketValidationInfo.Add(new TicketValidationInfo
                                {
                                    id = rd["id"].ToString().Trim(),
                                    dateheure_scan = rd["dateheure_scan"].ToString().Trim(),
                                    code_qr = rd["code_qr"].ToString().Trim(),
                                    tag_id = rd["tag_id"].ToString().Trim(),
                                    numero_phone = rd["numero_phone"].ToString().Trim(),
                                    numero_puce = rd["numero_puce"].ToString().Trim(),
                                    nom = rd["nom"].ToString().Trim(),
                                    prenoms = rd["prenoms"].ToString().Trim(),

                                });

                            }
                            conn.Close();

                        }
                    }


                }
            }
            catch (Exception ex)
            {
                result[0] = "Erreur rencontrée lors de la lecture des données";
                result[1] = ex.ToString();
            }

            return new JsonResult()
            {
                Data = TicketValidationInfo,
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