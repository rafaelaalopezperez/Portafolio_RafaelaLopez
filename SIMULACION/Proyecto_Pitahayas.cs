using System;
using System.Windows.Forms;
using System.Windows.Forms.DataVisualization.Charting;

namespace SimESPOL
{
    public partial class Proyecto_Pitahayas : Form
    {
        private Random rnd = new Random();

        public Proyecto_Pitahayas()
        {
            InitializeComponent();
        }

        private void btnSimular_Click(object sender, EventArgs e)
        {
            int cantidadPedida = 0;
            if (!int.TryParse(txtInputCantidad.Text, out cantidadPedida) || cantidadPedida <= 0)
            {
                MessageBox.Show("Por favor, ingresa una cantidad válida de pitahayas a comprar (solo números mayores a 0).", "Error de entrada", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                return;
            }

            listView1.Items.Clear();

            // --- CONFIGURACIÓN DE LA GRÁFICA ---
            chartGanancias.Series.Clear();
            Series serie = chartGanancias.Series.Add("Ganancia Diaria");
            serie.ChartType = SeriesChartType.Column;
            serie.Color = System.Drawing.Color.SteelBlue; // Color por defecto

            double maxGanancia = double.MinValue;
            double minGanancia = double.MaxValue;
            int indexMax = 0;
            int indexMin = 0;
            // -----------------------------------

            int diasSimulacion = 20;
            double costoUnitario = 0.33;
            double precioVenta = 0.50;
            double valorDevolucion = 0.05;
            double utilidadPorUnidad = 0.17;

            double gananciaTotal = 0;

            for (int i = 0; i < diasSimulacion; i++)
            {
                int rDia = rnd.Next(1, 101);
                int rDem = rnd.Next(1, 101);

                string tipoDia = "";
                int demanda = 0;

                if (rDia >= 1 && rDia <= 35) tipoDia = "Bueno";
                else if (rDia >= 36 && rDia <= 80) tipoDia = "Regular";
                else tipoDia = "Malo";

                if (tipoDia == "Bueno")
                {
                    if (rDem >= 1 && rDem <= 3) demanda = 40;
                    else if (rDem >= 4 && rDem <= 8) demanda = 50;
                    else if (rDem >= 9 && rDem <= 23) demanda = 60;
                    else if (rDem >= 24 && rDem <= 43) demanda = 70;
                    else if (rDem >= 44 && rDem <= 78) demanda = 80;
                    else if (rDem >= 79 && rDem <= 93) demanda = 90;
                    else demanda = 100;
                }
                else if (tipoDia == "Regular")
                {
                    if (rDem >= 1 && rDem <= 10) demanda = 40;
                    else if (rDem >= 11 && rDem <= 28) demanda = 50;
                    else if (rDem >= 29 && rDem <= 68) demanda = 60;
                    else if (rDem >= 69 && rDem <= 88) demanda = 70;
                    else if (rDem >= 89 && rDem <= 96) demanda = 80;
                    else demanda = 90;
                }
                else if (tipoDia == "Malo")
                {
                    if (rDem >= 1 && rDem <= 44) demanda = 40;
                    else if (rDem >= 45 && rDem <= 66) demanda = 50;
                    else if (rDem >= 67 && rDem <= 82) demanda = 60;
                    else if (rDem >= 83 && rDem <= 94) demanda = 70;
                    else demanda = 80;
                }

                int unidadesVendidas = Math.Min(demanda, cantidadPedida);
                int unidadesNoVendidas = Math.Max(0, cantidadPedida - demanda);
                int demandaInsatisfecha = Math.Max(0, demanda - cantidadPedida);

                double ingreso = unidadesVendidas * precioVenta;
                double costo = cantidadPedida * costoUnitario;
                double devolucion = unidadesNoVendidas * valorDevolucion;
                double perdidaExcesoDemanda = demandaInsatisfecha * utilidadPorUnidad;

                double gananciaDia = ingreso - perdidaExcesoDemanda - costo + devolucion;
                gananciaTotal += gananciaDia;

                // --- AGREGAR PUNTO A LA GRÁFICA Y EVALUAR MÁX/MÍN ---
                int index = serie.Points.AddXY(i + 1, gananciaDia);

                if (gananciaDia > maxGanancia)
                {
                    maxGanancia = gananciaDia;
                    indexMax = index;
                }
                if (gananciaDia < minGanancia)
                {
                    minGanancia = gananciaDia;
                    indexMin = index;
                }

                // --- AGREGAR FILA AL LISTVIEW ---
                ListViewItem fila = new ListViewItem((i + 1).ToString());

                fila.SubItems.Add(rDia.ToString());
                fila.SubItems.Add(tipoDia);

                fila.SubItems.Add(rDem.ToString());
                fila.SubItems.Add(demanda.ToString());

                fila.SubItems.Add(ingreso.ToString("0.00"));

                string strPerdida = perdidaExcesoDemanda > 0 ? "-" + perdidaExcesoDemanda.ToString("0.0") : "";
                fila.SubItems.Add(strPerdida);

                fila.SubItems.Add(costo.ToString("0.0"));

                string strDevolucion = devolucion > 0 ? "$" + devolucion.ToString("0.00") : "";
                fila.SubItems.Add(strDevolucion);

                fila.SubItems.Add(gananciaDia.ToString("0.0"));

                listView1.Items.Add(fila);
            }

            lblTotal.Text = "Ganancia Total: $" + gananciaTotal.ToString("0.00");

            // --- COLOREAR MEJOR Y PEOR DÍA AL FINAL DE LA SIMULACIÓN ---
            if (serie.Points.Count > 0)
            {
                serie.Points[indexMax].Color = System.Drawing.Color.ForestGreen;
                serie.Points[indexMax].Label = "Mejor\n$" + maxGanancia.ToString("0.00");
                serie.Points[indexMax].Font = new System.Drawing.Font("Arial", 8, System.Drawing.FontStyle.Bold);

                serie.Points[indexMin].Color = System.Drawing.Color.Crimson;
                serie.Points[indexMin].Label = "Peor\n$" + minGanancia.ToString("0.00");
                serie.Points[indexMin].Font = new System.Drawing.Font("Arial", 8, System.Drawing.FontStyle.Bold);
            }
        }
    }
}