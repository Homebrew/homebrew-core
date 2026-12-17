class Jackett < Formula
  desc "API Support for your favorite torrent trackers"
  homepage "https://github.com/Jackett/Jackett"
  url "https://github.com/Jackett/Jackett/archive/refs/tags/v0.25.204.tar.gz"
  sha256 "36a8bb277054fb4244ee97caeaa93cd480af0b3b86291033e986b6428b9f0608"
  license "GPL-2.0-only"
  head "https://github.com/Jackett/Jackett.git", branch: "master"

  bottle do
    manifest_sha256 "26e9880a6d21f9865f3c635498ad700cd5442273fe858d59625cbd6faedcdbb2"
    sha256 cellar: :any, arm64_golden_gate: "70d782fc0c121ad29f6ea199d13d1f0bb3910c7d4e281779e2cf1b3838d499fd"
    sha256 cellar: :any, arm64_tahoe:       "a52655972ce9034532d80bbd82687c88bc20235acbea0fe6ac71354ba8310146"
    sha256 cellar: :any, arm64_sequoia:     "73932aefdde16c0d7d169ed31d4cc61b809838e826ecfc9b2ea2557b9c785d7a"
    sha256 cellar: :any, arm64_linux:       "9821eb26ecb1161faa8efbf1490d9c2640958b91c1bd4e1d0f12ee1979e9a512"
    sha256 cellar: :any, x86_64_linux:      "64085aaceed5b2c14dfbeb11433fc4cc8f8fbbf360fe459e66f93d47d2efeef7"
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
