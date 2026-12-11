class Jackett < Formula
  desc "API Support for your favorite torrent trackers"
  homepage "https://github.com/Jackett/Jackett"
  url "https://github.com/Jackett/Jackett/archive/refs/tags/v0.25.136.tar.gz"
  sha256 "de6f0082ac67f38f820cebd78fdc7a354e985e3ccb82eb6286ca39271d080a53"
  license "GPL-2.0-only"
  head "https://github.com/Jackett/Jackett.git", branch: "master"

  bottle do
    manifest_sha256 "afd204339c52dc66f6fec4d4f1dc18a92a33827a1e14f93159a00f676b1176ff"
    sha256 cellar: :any, arm64_golden_gate: "28298dee7b95b16e3f1b05d92203a7fb0cab6dd2c72a77a5075e530c821d6021"
    sha256 cellar: :any, arm64_tahoe:       "77fd023ef573cbbbf8261df5c40377cf42b44864b058420c5f9e536a1772cb56"
    sha256 cellar: :any, arm64_sequoia:     "620868eab9c45e3b431d5172e47cd0f45566c9baba234b81c7bdd4e5bdcfd852"
    sha256 cellar: :any, arm64_linux:       "b42c28ede208600b1f4250ed627b76b57dcd86a8995837665e1fa0a539808c7c"
    sha256 cellar: :any, x86_64_linux:      "7ac0a48a2d780ef9a6e63ed83bbdc381a7590650100c7fda1c57dac4b9165c3d"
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
