class Jackett < Formula
  desc "API Support for your favorite torrent trackers"
  homepage "https://github.com/Jackett/Jackett"
  url "https://github.com/Jackett/Jackett/archive/refs/tags/v0.25.164.tar.gz"
  sha256 "7847d08ccd5d7e854577ffc34a7b30741400f2320b27d34d8e4b75ea58526769"
  license "GPL-2.0-only"
  head "https://github.com/Jackett/Jackett.git", branch: "master"

  bottle do
    manifest_sha256 "e72029aaf672eef147c8eb6a48ab6a0b92d8cdb8c282f81f2b0793146050c758"
    sha256 cellar: :any, arm64_golden_gate: "11776ddf911c8bbc11cfe60fb9da8a6203e0733ff0270504290778bad4fae841"
    sha256 cellar: :any, arm64_tahoe:       "9bbd0e42aea57edc895dff8a16d280d2716319493b32ee579bfeecb15a31da9c"
    sha256 cellar: :any, arm64_sequoia:     "8c2b22c8dda48ff8f98d2c36f21d5c9b3e535d59ffab1160f9e1158be9c28750"
    sha256 cellar: :any, arm64_linux:       "545961ac76ed966e4e4ee83a9f4117fc55db1a8fe774eb2bf981d1caf01009fa"
    sha256 cellar: :any, x86_64_linux:      "9ec0591525e810325d8b7a2154c94a7fe281119ef6adf5085e1406982c7869ac"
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
