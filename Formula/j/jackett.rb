class Jackett < Formula
  desc "API Support for your favorite torrent trackers"
  homepage "https://github.com/Jackett/Jackett"
  url "https://github.com/Jackett/Jackett/archive/refs/tags/v0.25.295.tar.gz"
  sha256 "2f53d305511f703a70893b91312adc5b5d85f67ede8646959dd9302cf6ba0e71"
  license "GPL-2.0-only"
  head "https://github.com/Jackett/Jackett.git", branch: "master"

  bottle do
    manifest_sha256 "fda9527b0c0ba552c9f8a5acded63291ceb13bd85a639daa5815d637dabad1a8"
    sha256 cellar: :any, arm64_golden_gate: "e6e48af8854216b4f9ade693631ff0763ed7151f03a9a785723ea9a84379153d"
    sha256 cellar: :any, arm64_tahoe:       "cc060225ce8ed4983a6c08715918fdb91b3115184cf92509699c3c531ea96d7c"
    sha256 cellar: :any, arm64_sequoia:     "af964148668364c6d8c7e99c8cecdef8ad7f0132a6f0a95f2e75014843393d38"
    sha256 cellar: :any, arm64_linux:       "f0a9806f8198a3c0bab2ac12006c3b53ec8557a7d6fccf7c79aa7693be734fec"
    sha256 cellar: :any, x86_64_linux:      "c7ca8ba0edf0f3aeea9363e18dfecb056f788e001a7f4ddf2c8384af68096a1e"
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
