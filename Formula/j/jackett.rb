class Jackett < Formula
  desc "API Support for your favorite torrent trackers"
  homepage "https://github.com/Jackett/Jackett"
  url "https://github.com/Jackett/Jackett/archive/refs/tags/v0.25.109.tar.gz"
  sha256 "45f0544b8a9b37bff84cca41a9d01748cb860a443caecb65af48927f5802c959"
  license "GPL-2.0-only"
  head "https://github.com/Jackett/Jackett.git", branch: "master"

  bottle do
    manifest_sha256 "ea0ea53e57fb653e537966a918398629555919c195a9d85f4269e54cbeb57334"
    sha256 cellar: :any, arm64_golden_gate: "dc36212edc556678bd58f434578936c0b60954a76a16f074bf0d3ac83aea52ee"
    sha256 cellar: :any, arm64_tahoe:       "c1ce11c963f2b847b9b1002a188a6210cad9835bc297e9f6f8833f20540c77b5"
    sha256 cellar: :any, arm64_sequoia:     "46b6a0f9c68336ede3aad34c84b72c0e04c45eb7363b1481715c34eb6d337a1e"
    sha256 cellar: :any, arm64_linux:       "17af16acdd7df74b49d3bdd95d98026d98e2e3855e9a2a68003e1d7caad5a23e"
    sha256 cellar: :any, x86_64_linux:      "e9bc43479b96c7911ab74af9bee14c35a3d9195be584e1b2a601e88e6b5290af"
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
