class Jackett < Formula
  desc "API Support for your favorite torrent trackers"
  homepage "https://github.com/Jackett/Jackett"
  url "https://github.com/Jackett/Jackett/archive/refs/tags/v0.25.221.tar.gz"
  sha256 "113a22d85d8befee9c6262c0463c654c736406dd51306264ee1ff22c26f45b1b"
  license "GPL-2.0-only"
  head "https://github.com/Jackett/Jackett.git", branch: "master"

  bottle do
    manifest_sha256 "f12aba0420c743eb99cbf279dbb4a59a904ea733cf1e170cbe6b8984ace07cc3"
    sha256 cellar: :any, arm64_golden_gate: "4eb446653081cc0b416a35823e9a1498a6da15d0d23072efb1a248c27d6b71c3"
    sha256 cellar: :any, arm64_tahoe:       "b9f293cc150e679e3ca4c46d0f76b7d7b5b0abf10d7847ee602c6605f1b97338"
    sha256 cellar: :any, arm64_sequoia:     "b5ba278f3895f3ba88f5138cdb594ab111d6f56660daf2d4bc37320be2ffdb8c"
    sha256 cellar: :any, arm64_linux:       "85aa0380815cd840fb010d11c39f2dfa65c50890e2829d15f6f3cbeef8d6706b"
    sha256 cellar: :any, x86_64_linux:      "ddbf0336c028a8573ccd660577dda0621d3a4c77b21aa341b09b23591531cd42"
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
