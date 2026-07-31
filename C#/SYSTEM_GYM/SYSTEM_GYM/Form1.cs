using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Data;
using System.Drawing;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using System.Windows.Forms;

namespace SYSTEM_GYM
{
    public partial class Form1 : Form
    {
        public Form1()
        {
            InitializeComponent();
        }

        private void pictureBox1_Click(object sender, EventArgs e)
        {

        }

        private void btnlogin_Click(object sender, EventArgs e)
        {
            string username = txtname.Text.Trim();
            string password = txtpass.Text.Trim();

            if (string.IsNullOrEmpty(username) || string.IsNullOrEmpty(password))
            {
                MessageBox.Show("សូមបញ្ចូល Username និង Password ឲ្យបានត្រឹមត្រូវ!", "Warning", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                return;
            }

            // Call Helper/DAL Method ដើម្បី Check SQL
            string role = CheckLoginFromDatabase(username, password);

            if (role == "Admin" || role == "Receptionist")
            {
                MessageBox.Show($"ចូលប្រព័ន្ធជោគជ័យ! ស្វាគមន៍ {username}", "Success", MessageBoxButtons.OK, MessageBoxIcon.Information);

                AdminDashboard mainForm = new AdminDashboard();
                mainForm.Show();
                this.Hide(); // លាក់ Login Form
            }
            else if (role == "Member")
            {
                MessageBox.Show($"ស្វាគមន៍សមាជិក {username}!", "Success", MessageBoxButtons.OK, MessageBoxIcon.Information);

                CustomerDashboard memberForm = new CustomerDashboard();
                memberForm.Show();
                this.Hide();
            }
            else
            {
                MessageBox.Show("Username ឬ Password មិនត្រឹមត្រូវទេ!", "Error", MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
        }
    }
}
