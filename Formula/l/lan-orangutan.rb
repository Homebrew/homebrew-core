class LanOrangutan < Formula
  desc "Self-hosted network scanner and device inventory with a web dashboard"
  homepage "https://github.com/291-Group/LAN-Orangutan"
  url "https://github.com/291-Group/LAN-Orangutan/archive/refs/tags/v4.0.2.tar.gz"
  sha256 "492ca0a243260bb24b913b94e75993795dd22ad6fd1e5e9b03e54e0489b07858"
  license "MIT"

  bottle do
    manifest_sha256 "13539ada6ca870e3af9ba2e035958db4faca5d2770d8f82e7c7aa37a8ade477e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "0db4dc2b8c42161312502fb96c3035ed20db3561c0d3cd828c5344f3f6ae3c17"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0db4dc2b8c42161312502fb96c3035ed20db3561c0d3cd828c5344f3f6ae3c17"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0db4dc2b8c42161312502fb96c3035ed20db3561c0d3cd828c5344f3f6ae3c17"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "9beef3fdaf83b1eaba5fc286ed98a2a043c1aaf3e9a1b2f7f8dd5cc9a987cdd4"
    sha256 cellar: :any,                 x86_64_linux:      "e3a265f5aa9953dc7ebb16c3f7cf58925c29727d26656e38b8a5fbfcc590e896"
  end

  depends_on "go" => :build
  depends_on "nmap"

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X github.com/291-Group/LAN-Orangutan/internal/cli.Version=#{version}
      -X github.com/291-Group/LAN-Orangutan/internal/cli.Commit=#{tap.user}
      -X github.com/291-Group/LAN-Orangutan/internal/cli.BuildDate=#{time.iso8601}
    ]
    system "go", "build", *std_go_args(ldflags:, output: bin/"orangutan"), "./cmd/orangutan"

    generate_completions_from_executable(bin/"orangutan", shell_parameter_format: :cobra)
  end

  service do
    run [opt_bin/"orangutan", "serve"]
    keep_alive true
    environment_variables PATH: std_service_path_env
    working_dir var
    log_path var/"log/lan-orangutan.log"
    error_log_path var/"log/lan-orangutan.log"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/orangutan version")

    ENV["ORANGUTAN_DATA_DIR"] = testpath/"data"
    system bin/"orangutan", "groups", "add", "Lab"
    assert_match "\"Lab\"", shell_output("#{bin}/orangutan groups --format json")
  end
end
