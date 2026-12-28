class LanOrangutan < Formula
  desc "Self-hosted network scanner and device inventory with a web dashboard"
  homepage "https://github.com/291-Group/LAN-Orangutan"
  url "https://github.com/291-Group/LAN-Orangutan/archive/refs/tags/v4.0.1.tar.gz"
  sha256 "b778e476c463217ef95fbf0049b8ac6769dbc942af6e8844aa5737d2b3a0be54"
  license "MIT"

  bottle do
    manifest_sha256 "e4be9156d01c6b7916c30c438e41056eb1e636eb2e4ab7a33ab895aebfded2d6"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "132151ddab7bf353265cf863ceb16d3ce56e3726b251059218fd295afd6920d9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "132151ddab7bf353265cf863ceb16d3ce56e3726b251059218fd295afd6920d9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "132151ddab7bf353265cf863ceb16d3ce56e3726b251059218fd295afd6920d9"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "14dda9ce7a43dcdc2ddab9596cb380521f763cea33d6e4da40d5f8c38440ca79"
    sha256 cellar: :any,                 x86_64_linux:      "1be64d6833a9d275d39891f55a012555809bfe4bb3d972ec496f53aa579929a9"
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
