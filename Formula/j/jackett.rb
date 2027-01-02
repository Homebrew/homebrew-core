class Jackett < Formula
  desc "API Support for your favorite torrent trackers"
  homepage "https://github.com/Jackett/Jackett"
  url "https://github.com/Jackett/Jackett/archive/refs/tags/v0.25.436.tar.gz"
  sha256 "62f5bae71c3fb0f91531b236a73f6e9337ee9d048f68df6b63d13f6c3f62d342"
  license "GPL-2.0-only"
  head "https://github.com/Jackett/Jackett.git", branch: "master"

  bottle do
    manifest_sha256 "d74c7d2f58d901b2f357a621c4e17f379327dd575d725a841b374792fb64f90b"
    sha256 cellar: :any, arm64_golden_gate: "8c1dd5e11df7d37e783b9a28383f11756bf8c99c9a3dd7bc03eb8a0fe5b49aa5"
    sha256 cellar: :any, arm64_tahoe:       "c03ee6021a6616b8b5adf8460819bc86a94f5d8e0db31e19a66e0ae40b380bcf"
    sha256 cellar: :any, arm64_sequoia:     "373f337651e133634dcb38df94339aaaa3d709b2aa5155d0089dc91686b5344d"
    sha256 cellar: :any, arm64_linux:       "01ce9c17c062abda3481622e1dcaa4c6361001004f6172baa282b613d18e9aee"
    sha256 cellar: :any, x86_64_linux:      "24a3ac6feb13242a85575751fc39df93d0501b2ed541ff602e80ed3d07b02e16"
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
