class Jackett < Formula
  desc "API Support for your favorite torrent trackers"
  homepage "https://github.com/Jackett/Jackett"
  url "https://github.com/Jackett/Jackett/archive/refs/tags/v0.25.204.tar.gz"
  sha256 "36a8bb277054fb4244ee97caeaa93cd480af0b3b86291033e986b6428b9f0608"
  license "GPL-2.0-only"
  head "https://github.com/Jackett/Jackett.git", branch: "master"

  bottle do
    manifest_sha256 "79d617af1cbaf7c0586cebfc805c38f936d270206d05b1ad95db58449155a7f1"
    sha256 cellar: :any, arm64_golden_gate: "874838d75f0db73deb1470da7c7358d34cac5cd109bf184fa966aeeb6674e91a"
    sha256 cellar: :any, arm64_tahoe:       "d4f03e6301a2a08f45f117ff5fb2f4f2cff49466085160af9e8b3e5732a25ace"
    sha256 cellar: :any, arm64_sequoia:     "867f847854d007be0242c4c5e14b782825e546f8b2969db6e4fd9d60c98e587a"
    sha256 cellar: :any, arm64_linux:       "d09249a3d0dfe21d42576903bbc9c878fdd903acf681d136e87ad9d9498b10b0"
    sha256 cellar: :any, x86_64_linux:      "42c210644e5737fdf6188916b0cb551d5f4062e41a55dac26259eb5227aeaf10"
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
