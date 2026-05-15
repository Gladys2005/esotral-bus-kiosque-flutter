using System;
using System.Collections.Generic;
using System.Data.SqlClient;
using System.Linq;
using System.Web;
using System.Web.Http;
using System.Web.Mvc;

namespace SotralWebApi.Controllers
{
    public class ListeQuestionsAnswerByUserController : ApiController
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

        public class QuestionInfo
        {
            public string question_id { get; set; }
            public string val { get; set; }
            public string reponse { get; set; }
        }

        // POST api/<controller>
        public JsonResult Post(string numero_phone, [FromBody]string value)
        {
            string[] result = new string[3];
            var QuestionInfo = new List<QuestionInfo>();

            string connString = System.Configuration.ConfigurationManager.ConnectionStrings["SegmentationConnection"].ConnectionString;

            try
            {
                using (SqlConnection conn = new SqlConnection(connString))
                {
                    conn.Open();
                    SqlCommand cmd = conn.CreateCommand();
                    cmd.CommandText = "select question_id, valeur, reponse from QuestionReponse q inner join question p on q.question_id=p.id  where q.user_id =(SELECT id FROM users where puce=(select numero_puce from Puces_NFC where numero_phone='" + numero_phone + "'))";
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
                            QuestionInfo.Add(new QuestionInfo
                            {
                                question_id = rd["question_id"].ToString().Trim(),
                                val = rd["valeur"].ToString().Trim(),
                                reponse = rd["reponse"].ToString().Trim(),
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
                Data = QuestionInfo,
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