class Sftpgo < Formula
  desc "Fully featured SFTP server with optional HTTP/S, FTP/S and WebDAV support"
  homepage "https://sftpgo.com/"
  url "https://github.com/drakkan/sftpgo/releases/download/v2.8.0/sftpgo_v2.8.0_src_with_deps.tar.xz"
  sha256 "413835f3e5b5f3b8ef86b6c0ae9cbc5a8127e5ed12d1fdad5e6bd5a7e8b8ace3"
  license "AGPL-3.0-only"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "fbebcf1803c60eef6ab66f3a68d0d30fc313973ce5c25afd476939608e03a9a3"
    sha256 arm64_golden_gate: "60e55e6af6d7430109f288eee29310214637c771446bb8cac1b6252f63abb3bf"
    sha256 arm64_tahoe:       "dc472f6f576a01ab436041527d020a03ab2a9d319bd6f2fa7c9be41dc67a9610"
    sha256 arm64_sequoia:     "3cabcbd9da9052901b4c8c637a1385fda9ad2df5ef28a7f55d6efd3ef492780f"
    sha256 arm64_linux:       "21d965613b705008a90ed776775f4adab5672cbde72c7f2c19d9c4e29b3b7a7f"
    sha256 x86_64_linux:      "2f9c506ad6704e5d89794a0ae390237f7438e2e51c572e0334d4b507e6e18583"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "1" if OS.linux? && Hardware::CPU.arm?

    git_sha = (buildpath/"VERSION.txt").read.lines.second.strip
    ldflags = %W[
      -X github.com/drakkan/sftpgo/v2/internal/util.additionalSharedDataSearchPath=#{opt_pkgshare}
      -X github.com/drakkan/sftpgo/v2/internal/version.commit=#{git_sha}
      -X github.com/drakkan/sftpgo/v2/internal/version.date=#{time.iso8601}
    ]
    tags = %w[
      nopgxregisterdefaulttypes
      disable_grpc_modules
    ]
    system "go", "build", *std_go_args(ldflags:, tags:)
    system bin/"sftpgo", "gen", "man", "-d", man1

    generate_completions_from_executable(bin/"sftpgo", "gen", "completion")

    inreplace "sftpgo.json" do |s|
      s.gsub! "\"users_base_dir\": \"\"", "\"users_base_dir\": \"#{var}/sftpgo/data\""
    end

    pkgetc.install "sftpgo.json"
    pkgshare.install "static", "templates", "openapi"
    (var/"sftpgo/env.d").mkpath
  end

  def caveats
    <<~EOS
      Default data location:

      #{var}/sftpgo

      Configuration file location:

      #{pkgetc}/sftpgo.json
    EOS
  end

  service do
    run [opt_bin/"sftpgo", "serve", "--config-file", etc/"sftpgo/sftpgo.json", "--log-file-path",
         var/"sftpgo/log/sftpgo.log"]
    keep_alive true
    require_root true
    working_dir var/"sftpgo"
  end

  test do
    expected_output = "ok"
    http_port = free_port
    sftp_port = free_port
    ENV["SFTPGO_HTTPD__BINDINGS__0__PORT"] = http_port.to_s
    ENV["SFTPGO_HTTPD__BINDINGS__0__ADDRESS"] = "127.0.0.1"
    ENV["SFTPGO_SFTPD__BINDINGS__0__PORT"] = sftp_port.to_s
    ENV["SFTPGO_SFTPD__BINDINGS__0__ADDRESS"] = "127.0.0.1"
    ENV["SFTPGO_SFTPD__HOST_KEYS"] = "#{testpath}/id_ecdsa,#{testpath}/id_ed25519"
    ENV["SFTPGO_LOG_FILE_PATH"] = ""
    with_test_process(bin/"sftpgo", "serve", "--config-file", "#{pkgetc}/sftpgo.json") do
      sleep 5
      assert_match expected_output, shell_output("curl -s 127.0.0.1:#{http_port}/healthz")
      system "ssh-keyscan", "-p", sftp_port.to_s, "127.0.0.1"
    end
  end
end
