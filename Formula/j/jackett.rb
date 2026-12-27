class Jackett < Formula
  desc "API Support for your favorite torrent trackers"
  homepage "https://github.com/Jackett/Jackett"
  url "https://github.com/Jackett/Jackett/archive/refs/tags/v0.25.282.tar.gz"
  sha256 "7c773b8277e03f17b82c0e6e846de71e432e55b2126b09e941c8206c509ccc27"
  license "GPL-2.0-only"
  head "https://github.com/Jackett/Jackett.git", branch: "master"

  bottle do
    manifest_sha256 "70e9f24501c78b4aad516cc7fbdc0dc2ef2402e2f9ea1f7eedd0cbaeb255a62d"
    sha256 cellar: :any, arm64_golden_gate: "f0d11e966ee5cbdc1172dd11dd3ca41d8462a801a576a4f524da9742bc8060ed"
    sha256 cellar: :any, arm64_tahoe:       "9daa531cfc02a66a337e185cf706eb2de611b4eff826678b869c0b8032d1d054"
    sha256 cellar: :any, arm64_sequoia:     "25c9d0779695ebda39368f7f2dc4b2be35b2bdba2baeee08c32413f3c85e7c48"
    sha256 cellar: :any, arm64_linux:       "d47804506bd9d061cc898a2be4a39e3023c9a63ef8a5ac217e75b48d46961ed0"
    sha256 cellar: :any, x86_64_linux:      "3de5aeff32100a8438f7bbd5b7958c7147d2f17674f21cbbd495c2ef93a2103c"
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
