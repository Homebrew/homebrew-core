class Jackett < Formula
  desc "API Support for your favorite torrent trackers"
  homepage "https://github.com/Jackett/Jackett"
  url "https://github.com/Jackett/Jackett/archive/refs/tags/v0.25.212.tar.gz"
  sha256 "822e75593acf1678790d1efe9a93ef1c66f626c651f9a2fbd8b5cb55f5693678"
  license "GPL-2.0-only"
  head "https://github.com/Jackett/Jackett.git", branch: "master"

  bottle do
    manifest_sha256 "b87f62065d32bc3470ccabe2f5072d88c00293f1ee046fd054a703dee29aaf22"
    sha256 cellar: :any, arm64_golden_gate: "205225323b798294095b3e8a70e502681f18b3ad531d6f0f142735ee5c27f30b"
    sha256 cellar: :any, arm64_tahoe:       "d7fc818bee089aedba18de9f6475b61bce87663bc2ffe6fbc299d2ebccd59159"
    sha256 cellar: :any, arm64_sequoia:     "84914295a0345ddda660e97df5ce6c4c0a223f04dde09682ef14b79b32b66723"
    sha256 cellar: :any, arm64_linux:       "0d8eb10cdea01152899d7bdcd3d74abd5a95d037522c013cefba9977dc89f26a"
    sha256 cellar: :any, x86_64_linux:      "e6946b02e8e89983e3b094ce7d0cf16168400dd77d8a31f37dabf3aa0b2c4cb6"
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
