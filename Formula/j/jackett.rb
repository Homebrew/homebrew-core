class Jackett < Formula
  desc "API Support for your favorite torrent trackers"
  homepage "https://github.com/Jackett/Jackett"
  url "https://github.com/Jackett/Jackett/archive/refs/tags/v0.25.242.tar.gz"
  sha256 "a673f51a4c97c935c795441b213f5aba82088875d2fba2740abb9cfafc38ade0"
  license "GPL-2.0-only"
  head "https://github.com/Jackett/Jackett.git", branch: "master"

  bottle do
    manifest_sha256 "fca9857eda37ffeda5f2f95bcb2a3dd5892a3b55d3745b788208f31c08bf3388"
    sha256 cellar: :any, arm64_golden_gate: "aa181111c1c9b07e509bc00e580ee01d02d4d724d5c026b15cb8c7e22da814cb"
    sha256 cellar: :any, arm64_tahoe:       "077f166088925bb023a2dce519edd93359c99dac5422cdbf5ac49b93b92da713"
    sha256 cellar: :any, arm64_sequoia:     "d9d8b7b100bc0134b7d80fe328f6beb9bb399eb8df597b4fff825d34d410a595"
    sha256 cellar: :any, arm64_linux:       "c3e00fbb899bd9fa23cf7c67b7babf8dbc2828972f7a833e10333431242f0306"
    sha256 cellar: :any, x86_64_linux:      "429d5f1e3fc2ea079f1644d384a19e8f74307c369801660f8e75a9a991943902"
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
