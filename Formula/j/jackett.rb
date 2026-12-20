class Jackett < Formula
  desc "API Support for your favorite torrent trackers"
  homepage "https://github.com/Jackett/Jackett"
  url "https://github.com/Jackett/Jackett/archive/refs/tags/v0.25.225.tar.gz"
  sha256 "51042fc2bed45a7c1ea51d84c7e5ea06ca6b37b035c4726a789d7dbf517114d9"
  license "GPL-2.0-only"
  head "https://github.com/Jackett/Jackett.git", branch: "master"

  bottle do
    manifest_sha256 "2b2e916bbf03668eff96c67d8e7952103f3413a22c64d938db11245c68284ea2"
    sha256 cellar: :any, arm64_golden_gate: "a90da68f0a1367264734f064c5c290de9e21967ae9aa8b5ceccd89f4d6493c93"
    sha256 cellar: :any, arm64_tahoe:       "b4d516be96cf8cc91e1f91eaec1e5e98f1ae29e1e1c7c84b439c88fee0c6cf8e"
    sha256 cellar: :any, arm64_sequoia:     "b1f84c6b2848c12a3a3faee5c19a3cc3a059ff0a71ebfe8626177d6af320c1a1"
    sha256 cellar: :any, arm64_linux:       "6787fc7567704a18d2396a5fc88e0ddcc4bcfe5d167b90e2fcfb98232901e91c"
    sha256 cellar: :any, x86_64_linux:      "ef8eefff91857ad7e3f13ecdafe573910a5bcd6afa4e229a6001e3e45ebe520a"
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
