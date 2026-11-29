class Jackett < Formula
  desc "API Support for your favorite torrent trackers"
  homepage "https://github.com/Jackett/Jackett"
  url "https://github.com/Jackett/Jackett/archive/refs/tags/v0.25.57.tar.gz"
  sha256 "cec195a223e62c1a8a5ceb19fa4099decb85a7a011fb074da0b42440177330a5"
  license "GPL-2.0-only"
  head "https://github.com/Jackett/Jackett.git", branch: "master"

  bottle do
    manifest_sha256 "dd5920b7ad88ec2f00e6a45cd579b1c3a837e4e5cdc883d4fbfaf7e48c02648e"
    sha256 cellar: :any, arm64_golden_gate: "2ba555d4a2699b4763f97290b2e0b9942a3032ec61a43e8a96c64001e195ed57"
    sha256 cellar: :any, arm64_tahoe:       "6922cff5b7c645a88b606ac0890858e0872a6ed28eead8816872b4d4ada0639b"
    sha256 cellar: :any, arm64_sequoia:     "76fe6dbf60741be4e698a4fdfb5c631361093b0ab6d0a2c092de2d23e748f14e"
    sha256 cellar: :any, arm64_linux:       "4c76107428088902442f44609a08c07841410561b8420db715f402daf653b2f7"
    sha256 cellar: :any, x86_64_linux:      "39205a445f8cd4f6212901af8a36f7eecac3691c017b205ada7d31037a48f28d"
  end

  depends_on "dotnet@10"

  allow_network_access! :test

  def dotnet = dep("dotnet").to_formula

  def fetch
    ENV["XDG_RUNTIME_DIR"] = buildpath

    system "dotnet", "restore", "src/Jackett.Server", "--use-current-runtime"
  end

  def install
    ENV["DOTNET_CLI_TELEMETRY_OPTOUT"] = "1"
    ENV["DOTNET_SYSTEM_GLOBALIZATION_INVARIANT"] = "1"
    ENV["XDG_RUNTIME_DIR"] = buildpath

    args = %W[
      --configuration Release
      --framework net#{dotnet.version.major_minor}
      --output #{libexec}
      --no-self-contained
      --use-current-runtime
    ]
    if build.stable?
      args += %W[
        /p:AssemblyVersion=#{version}
        /p:FileVersion=#{version}
        /p:InformationalVersion=#{version}
        /p:Version=#{version}
      ]
    end

    system "dotnet", "publish", "src/Jackett.Server", *args

    (bin/"jackett").write_env_script libexec/"jackett", "--NoUpdates",
      DOTNET_ROOT: "${DOTNET_ROOT:-#{dotnet.opt_libexec}}"
  end

  service do
    run opt_bin/"jackett"
    keep_alive true
    working_dir opt_libexec
    log_path var/"log/jackett.log"
    error_log_path var/"log/jackett.log"
  end

  test do
    # The sandbox denies FSEvents, so .NET's config file watcher would hang
    ENV["DOTNET_USE_POLLING_FILE_WATCHER"] = "1" if OS.mac?

    assert_match(/^Jackett v#{Regexp.escape(version)}$/, shell_output("#{bin}/jackett --version 2>&1; true"))

    port = free_port

    pid = spawn bin/"jackett", "-d", testpath, "-p", port.to_s

    begin
      sleep 15
      assert_match "<title>Jackett</title>", shell_output("curl -b cookiefile -c cookiefile -L --silent http://localhost:#{port}")
    ensure
      Process.kill "TERM", pid
      Process.wait pid
    end
  end
end
