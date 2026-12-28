class Jackett < Formula
  desc "API Support for your favorite torrent trackers"
  homepage "https://github.com/Jackett/Jackett"
  url "https://github.com/Jackett/Jackett/archive/refs/tags/v0.25.307.tar.gz"
  sha256 "bbd06b69172e193f55ad21bf604cd151b8f3a2350e377693d191e1edb104278e"
  license "GPL-2.0-only"
  head "https://github.com/Jackett/Jackett.git", branch: "master"

  bottle do
    manifest_sha256 "2098894e4217418585ee55f74b636aa2e2a7936183440de6846a45c1852b8866"
    sha256 cellar: :any, arm64_golden_gate: "4f7e441e6e8c2424087d2c3f80cc0544bd28c2606ca1b03ddd40b15e7a42db9b"
    sha256 cellar: :any, arm64_tahoe:       "25bdc1f1c8966d684920ce20c719f5228de86fcac02604af5e9975a0bf8f008e"
    sha256 cellar: :any, arm64_sequoia:     "b35322f93ed8d7410a59895a5905536bd3d603fd6a3f086978bd46a61f4192a9"
    sha256 cellar: :any, arm64_linux:       "295ebccbc807548ab5d2daee45d39ed261c88c16b51b117687311f5dac804b64"
    sha256 cellar: :any, x86_64_linux:      "7caf94649fafc8fc4083c66a3f248d642a2df5b9b0c814dbce82365483b42f84"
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

    with_test_process(bin/"jackett", "-d", testpath, "-p", port.to_s) do
      sleep 15
      assert_match "<title>Jackett</title>", shell_output("curl -b cookiefile -c cookiefile -L --silent http://localhost:#{port}")
    end
  end
end
