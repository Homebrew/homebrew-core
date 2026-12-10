class Jackett < Formula
  desc "API Support for your favorite torrent trackers"
  homepage "https://github.com/Jackett/Jackett"
  url "https://github.com/Jackett/Jackett/archive/refs/tags/v0.25.126.tar.gz"
  sha256 "3bb58b8fd8f28f6d48637a0a7d846b71515d428b46272beef808c0c31d70b871"
  license "GPL-2.0-only"
  head "https://github.com/Jackett/Jackett.git", branch: "master"

  bottle do
    manifest_sha256 "8eee2d32bd53ffb028a0156ac1af3d41855ed0e43d750482bb5f4559e39dc219"
    sha256 cellar: :any, arm64_golden_gate: "90e212639345d9b5c4af5b601509234f9da9490c16d68f7ab686ac955e3cd14d"
    sha256 cellar: :any, arm64_tahoe:       "f3e9127feacfec0bec536e3c6be39c93531772a04eed3b8fb1f5125d391524aa"
    sha256 cellar: :any, arm64_sequoia:     "60fc385d5b23730c5e0e800be1f702e3db6518c3076e8191aa6a1976f850b5c5"
    sha256 cellar: :any, arm64_linux:       "e95686c5e2dfead16f6f2b008f7ee7f75b7a590cc09d1ca511348c16959b8fb7"
    sha256 cellar: :any, x86_64_linux:      "c9a69f8a187f9217678f8f68c733714de106c3e1ac9d33b9bef12316fccd9a11"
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
