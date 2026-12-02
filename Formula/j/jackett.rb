class Jackett < Formula
  desc "API Support for your favorite torrent trackers"
  homepage "https://github.com/Jackett/Jackett"
  url "https://github.com/Jackett/Jackett/archive/refs/tags/v0.25.77.tar.gz"
  sha256 "e086149d60aec02501845d105bd3a6e41537887405fb968870e0023d025359a8"
  license "GPL-2.0-only"
  head "https://github.com/Jackett/Jackett.git", branch: "master"

  bottle do
    manifest_sha256 "03a2d440e9851459d5f29cbc46219d9ae6cb043156eb51502982256d03c27284"
    sha256 cellar: :any, arm64_golden_gate: "ca298d8a0b684946ed1bdd5c0ca4b24def41d51ddaf13c7350e7b8877b28a6cb"
    sha256 cellar: :any, arm64_tahoe:       "ffff8f480acc3695936d42e2b20192d831e6331f7a3cca3ce08dd7e1583435cb"
    sha256 cellar: :any, arm64_sequoia:     "4119f2875f7a166264d25dc6a61041a920202b3955726483093d6d12fb26cf09"
    sha256 cellar: :any, arm64_linux:       "0d13d11bac88cf397e21d1d22be4a3cf3d1cdd82f9d9ac3ed3a5d7d549b77cb5"
    sha256 cellar: :any, x86_64_linux:      "52f34c480836d70140c871b61b736e18fb572d40e29e5268db02d607cfe12a17"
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
