class Jackett < Formula
  desc "API Support for your favorite torrent trackers"
  homepage "https://github.com/Jackett/Jackett"
  url "https://github.com/Jackett/Jackett/archive/refs/tags/v0.25.407.tar.gz"
  sha256 "f304be6ead594cef906b226acf43433ceb2317d613dc87f1be964448e3edaead"
  license "GPL-2.0-only"
  head "https://github.com/Jackett/Jackett.git", branch: "master"

  bottle do
    manifest_sha256 "9ff4fe6f29bdbdf866ad70fff1a7af24102437ab13d0b7d6b416989a19c4a118"
    sha256 cellar: :any, arm64_golden_gate: "a31f9da0ad5ddb24c6787c62743331bd7473a9540ef2f7454f8e7b33423ee629"
    sha256 cellar: :any, arm64_tahoe:       "79ae5d893140e496c199eec52461071389540a9c3f75fe8b3c59489e396b4d0f"
    sha256 cellar: :any, arm64_sequoia:     "bade7a913f0f4d0eda5b86a2f714437428578971b4745c69a4777e557e6c0b6e"
    sha256 cellar: :any, arm64_linux:       "e92ea45dfdbe63dcee87cca714fa1bafd363b80738244134945c14bca8b03679"
    sha256 cellar: :any, x86_64_linux:      "10c8a8e42d5a8cfef03f92ce0fa5ff517714808f3867acb27f8e8c803186b5ee"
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
