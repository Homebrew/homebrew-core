class Jackett < Formula
  desc "API Support for your favorite torrent trackers"
  homepage "https://github.com/Jackett/Jackett"
  url "https://github.com/Jackett/Jackett/archive/refs/tags/v0.25.103.tar.gz"
  sha256 "6bf0b07064c4b2fbd9d58c292d1db1823faae323db2c201da070e76b4fc4f05c"
  license "GPL-2.0-only"
  head "https://github.com/Jackett/Jackett.git", branch: "master"

  bottle do
    manifest_sha256 "bc8730e65d25a930f58f4da51ab48cfb439129aec6bbaa398aac5bf921a203c2"
    sha256 cellar: :any, arm64_golden_gate: "34b1b03a4dae9865a4e035214cb0748b66b9ea31d793c6bf3f9fcb6dc6fb9a0d"
    sha256 cellar: :any, arm64_tahoe:       "e50b881ea050cb7989cd1d39be0df256e7d3deb0cc125fbc983067c50ce1c58d"
    sha256 cellar: :any, arm64_sequoia:     "3d7d6ed0ba9c2bc1a66d08c2d4203995879470a4b0170df6b973099d47cd2180"
    sha256 cellar: :any, arm64_linux:       "e2e3bad71e73ae804bc0b89171a38bc20da7d962af4ce732cc626e55c11d9562"
    sha256 cellar: :any, x86_64_linux:      "be37a7929736cc7ae470e6c80728954ffcee84259c03c941c675ef0640dab96b"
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
