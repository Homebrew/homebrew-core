class Jackett < Formula
  desc "API Support for your favorite torrent trackers"
  homepage "https://github.com/Jackett/Jackett"
  url "https://github.com/Jackett/Jackett/archive/refs/tags/v0.25.360.tar.gz"
  sha256 "e9054534614795afbefbad03e94228e7f8314b96f346de407c1449259435bd32"
  license "GPL-2.0-only"
  head "https://github.com/Jackett/Jackett.git", branch: "master"

  bottle do
    manifest_sha256 "5e8ebe271dd46cb452a58805482ecf9da4e3a7fe06de3c737d1942d25a30985a"
    sha256 cellar: :any, arm64_golden_gate: "7987d3df3df7f3b36b07a067f4f571879cd42750c5bfcc445e418947e70dd0bb"
    sha256 cellar: :any, arm64_tahoe:       "9f24af1972ccecd24ba92c5b748d71f0417acdb4c667de489855eb9c4488abc5"
    sha256 cellar: :any, arm64_sequoia:     "1e07a9ca1e504676113b5ebff3a0db40f67050fdd71e9d8755588c0b216077e0"
    sha256 cellar: :any, arm64_linux:       "d699d0708617aebd3aa997835fc347692fa9f9ebe47be21160db70ad5246502a"
    sha256 cellar: :any, x86_64_linux:      "1eb3e5073d51d858bbee61610df092e2c8216943185b7a3eb8c7e1c5ba1d593c"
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
