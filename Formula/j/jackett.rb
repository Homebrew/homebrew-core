class Jackett < Formula
  desc "API Support for your favorite torrent trackers"
  homepage "https://github.com/Jackett/Jackett"
  url "https://github.com/Jackett/Jackett/archive/refs/tags/v0.25.176.tar.gz"
  sha256 "0ecd1b7dc607d59df7e072ff8aca9f735bdcad24a656c57258162971c3649f41"
  license "GPL-2.0-only"
  head "https://github.com/Jackett/Jackett.git", branch: "master"

  bottle do
    manifest_sha256 "f6029474fcc4fe1b094fb4dd1c65916fa44c74be6d1f2d94d6799d3919215c34"
    sha256 cellar: :any, arm64_golden_gate: "c80435c905d520d0b78780b7ec4ece0cd2ce6f63be6bd3cb4b49b96814457817"
    sha256 cellar: :any, arm64_tahoe:       "087ed984b4279d215b1f98c23aed1ec9f5a27de66e59d5a1a997036da19298b8"
    sha256 cellar: :any, arm64_sequoia:     "9e5a0b6bed986ac9392412be41a3045d285af98ebc46b3803ea1251e9d550c85"
    sha256 cellar: :any, arm64_linux:       "8bfbc38ce77799625957800e7c8c736a9a49942aeebdf2290be08945ad36f1d4"
    sha256 cellar: :any, x86_64_linux:      "701f43264f821173a36b0885d2f609c7eaa601ca1892a776efccfdb2fdb77153"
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
