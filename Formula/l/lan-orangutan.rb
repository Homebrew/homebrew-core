class LanOrangutan < Formula
  desc "Self-hosted network scanner and device inventory with a web dashboard"
  homepage "https://github.com/291-Group/LAN-Orangutan"
  url "https://github.com/291-Group/LAN-Orangutan/archive/refs/tags/v4.1.0.tar.gz"
  sha256 "d2f02f4c6d9dd377a54ee5e3d2e6fbb2f28f9a4133a78d13529719b4b5e71386"
  license "MIT"

  bottle do
    manifest_sha256 "ac32ae69df92b062927d98b79e44b57a8fbac56f163b3866b5f175cd8b4e1612"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2b539971f98c164d99c0bf07ccb3c9e0741ad196dd23000c62db58857b86aa54"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2b539971f98c164d99c0bf07ccb3c9e0741ad196dd23000c62db58857b86aa54"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2b539971f98c164d99c0bf07ccb3c9e0741ad196dd23000c62db58857b86aa54"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "9bae09fcc52b9ea4f588da6e774bc974a8d645b6e36fcb448b9c27cc61f3e1a1"
    sha256 cellar: :any,                 x86_64_linux:      "f836c16aeb337060d4e11c08c38e1f3a290185f96d207a07a968f5b7e50bc9ef"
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
