class Jackett < Formula
  desc "API Support for your favorite torrent trackers"
  homepage "https://github.com/Jackett/Jackett"
  url "https://github.com/Jackett/Jackett/archive/refs/tags/v0.25.273.tar.gz"
  sha256 "ba0e1d8bbd8434fcd9a58061b572821cf351b0b83632765235541f54949435ff"
  license "GPL-2.0-only"
  head "https://github.com/Jackett/Jackett.git", branch: "master"

  bottle do
    manifest_sha256 "f893fc46e1c4432fad134c4c1a0b3fad6428f70cdbad612fe5e8d9e1d79dd310"
    sha256 cellar: :any, arm64_golden_gate: "a15567bd218db06db8e64f170bac5e95165af7168b5e36ca2a953edf2b43b57d"
    sha256 cellar: :any, arm64_tahoe:       "9f1d2ca3b6a7f5c671da53b9331275549111482b40e1c67bd1c17480a734e83c"
    sha256 cellar: :any, arm64_sequoia:     "ca3084da265db3175b63458ffd7f9dae617837ab24cbd33cac996957bf5569cb"
    sha256 cellar: :any, arm64_linux:       "6885f3a3893473013d271c3f1592debcf892c15b143e519a05935b548e779907"
    sha256 cellar: :any, x86_64_linux:      "547d199c1d0a225cbc072a6c79d8c349fa804a938d3fb2b91813d812709aed80"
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
