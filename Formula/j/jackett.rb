class Jackett < Formula
  desc "API Support for your favorite torrent trackers"
  homepage "https://github.com/Jackett/Jackett"
  url "https://github.com/Jackett/Jackett/archive/refs/tags/v0.25.267.tar.gz"
  sha256 "2ff3c6018551d1a3dc45e82fa2d6c4116322901e64e454d238c44d9d392eff83"
  license "GPL-2.0-only"
  head "https://github.com/Jackett/Jackett.git", branch: "master"

  bottle do
    manifest_sha256 "eb4e373e548ce16ca28d2ff22c46daa35af97055aa555bc00a4ce0ccf23c21b4"
    sha256 cellar: :any, arm64_golden_gate: "a52a38bc591a5dd7cac3dc3d215f7dcaaa842c0380f60a0566fd330f7c10330c"
    sha256 cellar: :any, arm64_tahoe:       "5e75ca5979a128d90771ea144e682be7ce5d0be2b93d7375a3941859cc97ce86"
    sha256 cellar: :any, arm64_sequoia:     "faaad8b780b04dc26e1473a18889591a63f961f1ce08d761699f7d68d3a0bb24"
    sha256 cellar: :any, arm64_linux:       "25383cbf83b951006ab79b18fb49d7b3b6a523727053948a19e90b8091d3afa1"
    sha256 cellar: :any, x86_64_linux:      "98b1fcee07289f6b54dd4649b8504ab5f62e23366e3db19bad156ff9a732dd4c"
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
