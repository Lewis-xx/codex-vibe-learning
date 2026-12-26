using System;
using System.Diagnostics;
using System.IO;
using System.Reflection;
using System.Text;
using System.Windows.Forms;

[assembly: AssemblyTitle("Codex Vibe Learning")]
[assembly: AssemblyProduct("Codex Vibe Learning")]
[assembly: AssemblyCompany("Lewis-xx")]
[assembly: AssemblyVersion("1.0.0.0")]

internal static class Launcher
{
    [STAThread]
    private static int Main(string[] args)
    {
        bool stop = args.Length == 1 && args[0] == "stop";
        string root = AppDomain.CurrentDomain.BaseDirectory;
        string data = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData),
                                   "CodexVibeLearning", "learning-data");
        try
        {
            var start = new ProcessStartInfo {
                FileName = Path.Combine(root, "runtime", "node.exe"),
                WorkingDirectory = Path.Combine(root, "app"),
                Arguments = stop ? "serve.mjs stop" : "serve.mjs",
                UseShellExecute = false, CreateNoWindow = true,
                RedirectStandardError = true, StandardErrorEncoding = Encoding.UTF8
            };
            start.EnvironmentVariables["VIBE_LEARNING_INSTALLED"] = "1";
            start.EnvironmentVariables["VIBE_LEARNING_HOME"] = data;
            start.EnvironmentVariables["VIBE_LEARNING_PORT"] = "4180";
            start.EnvironmentVariables.Remove("NODE_OPTIONS");
            using (var process = Process.Start(start))
            {
                string error = process.StandardError.ReadToEnd();
                process.WaitForExit();
                if (process.ExitCode != 0)
                    throw new InvalidOperationException(error.Trim());
            }
            return 0;
        }
        catch (Exception e)
        {
            if (!stop) MessageBox.Show("启动失败。请检查本机端口 4180 和安装文件。\n\n" + e.Message +
                "\n\n日志位置：" + Path.Combine(data, "server.log"), "Codex Vibe Learning",
                MessageBoxButtons.OK, MessageBoxIcon.Error);
            return 1;
        }
    }
}
