class Jackett < Formula
  desc "API Support for your favorite torrent trackers"
  homepage "https://github.com/Jackett/Jackett"
  url "https://github.com/Jackett/Jackett/archive/refs/tags/v0.25.103.tar.gz"
  sha256 "6bf0b07064c4b2fbd9d58c292d1db1823faae323db2c201da070e76b4fc4f05c"
  license "GPL-2.0-only"
  head "https://github.com/Jackett/Jackett.git", branch: "master"

  bottle do
    manifest_sha256 "ac60c911b9ea51611a098c30d39082361d3cd9cde537c470dce2d085d3aca2ca"
    sha256 cellar: :any, arm64_golden_gate: "63588a3f2b2db2e5df51f1759a1dc5fc8bf3fc42f66089f03dda5a1be974de55"
    sha256 cellar: :any, arm64_tahoe:       "6cc75b847a74495dbfabafca4fc85bec120a97d6e1bc01603477e2458a9fc1cf"
    sha256 cellar: :any, arm64_sequoia:     "771b36157db2087f00bfae1d2f4663ec6883ff882b55caee2f5612431c8cb4da"
    sha256 cellar: :any, arm64_linux:       "fbbb6c49f8a7a0b831a9401988d0a499286c031b2af03f88e8a1babf662540d1"
    sha256 cellar: :any, x86_64_linux:      "5b8c46e939e9cda11272fe0c568418d5a29aa229214fc32c4099bb91600d02ee"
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
