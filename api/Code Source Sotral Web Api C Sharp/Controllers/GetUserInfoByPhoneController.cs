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
    public class GetUserInfoByPhoneController : ApiController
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

        public class UserInfo
        {
            public string id { get; set; }
            public string numero_phone { get; set; }
            public string tag_id { get; set; }
            public string numero_puce { get; set; }
            public string nom { get; set; }
            public string prenoms { get; set; }
            public string numero_carte_etudiant { get; set; }
            public string annee_academique { get; set; }
            public string status { get; set; }
            public string date_expiration { get; set; }


        }

        // POST api/<controller>
        public JsonResult Post(string numero_phone, [FromBody]string value)
        {
            string[] result = new string[3];
            var UserInfo = new List<UserInfo>();
            var statuspuce = "";

            string connString = System.Configuration.ConfigurationManager.ConnectionStrings["SegmentationConnection"].ConnectionString;

            try
            {
                using (SqlConnection conn = new SqlConnection(connString))
                {
                    conn.Open();
                    SqlCommand cmd = conn.CreateCommand();
                    cmd.CommandText = "select u.id as id,u.nom as nom,u.prenoms as prenoms,p.status as status,u.annee_academique as annee_academique,u.numero_carte_etudiant as numero_carte_etudiant,FORMAT(date_exp, 'yyyyMMddHHmmss') as date_exp, p.tag_id_puce as tag_id, p.numero_puce as numero_puce,p.numero_phone as numero_phone from users u inner join Puces_NFC p on u.puce=p.numero_puce and p.numero_phone='" + numero_phone + "'";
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
                            if (rd["status"].ToString().Trim() == "True")
                            { statuspuce = "1"; }
                            else { statuspuce = "0"; }
                            UserInfo.Add(new UserInfo
                            {
                                id = rd["id"].ToString().Trim(),
                                numero_phone = rd["numero_phone"].ToString().Trim(),
                                numero_puce = rd["numero_puce"].ToString().Trim(),
                                tag_id = rd["tag_id"].ToString().Trim(),
                                nom = rd["nom"].ToString().Trim(),
                                prenoms = rd["prenoms"].ToString().Trim(),
                                numero_carte_etudiant = rd["numero_carte_etudiant"].ToString().Trim(),
                                annee_academique = rd["annee_academique"].ToString().Trim(),
                                status = statuspuce,
                                date_expiration = rd["date_exp"].ToString().Trim()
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
                Data = UserInfo,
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