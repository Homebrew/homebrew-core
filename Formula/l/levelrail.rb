class Levelrail < Formula
  desc "Command-line client for the Levelrail self-hosted deployment platform"
  homepage "https://levelrail.com"
  url "https://github.com/glincker/levelrail/archive/refs/tags/v1.6.3.tar.gz"
  sha256 "3c2e5e49a46cf503922fd2bb0bccf6215b6081117a62ca070df59ea4ca7c2f78"
  license "Apache-2.0"
  head "https://github.com/glincker/levelrail.git", branch: "main"

  bottle do
    manifest_sha256 "c2a525d4664616e172056ca19fe99ed2fca9b2aa1b489d1a64d42099292f2b87"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9e58256af4a0963d65d891ae72739de2b273d5debf9dbd1175f4f059ea76e3e5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9e58256af4a0963d65d891ae72739de2b273d5debf9dbd1175f4f059ea76e3e5"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9e58256af4a0963d65d891ae72739de2b273d5debf9dbd1175f4f059ea76e3e5"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "f5a7e1f64515a123288bd8f52f914ac708b1cfbb2cbbfa8e4021e31d8ee50c49"
    sha256 cellar: :any,                 x86_64_linux:      "f8ed07cd55bf2e131c038b868bbfd1cbbb01e683dbae40bcaece710ab8967783"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X github.com/glincker/levelrail/internal/version.Version=v#{version}"
    system "go", "build", *std_go_args(output: bin/"levelrail-cli", ldflags:), "./cmd/levelrail-cli"
    generate_completions_from_executable(bin/"levelrail-cli", "completion")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/levelrail-cli version")

    (testpath/"compose.yaml").write <<~YAML
      services:
        web:
          image: nginx:alpine
          ports:
            - "8080:80"
    YAML

    output = shell_output("#{bin}/levelrail-cli apps validate --file #{testpath}/compose.yaml --json")
    assert_match "\"format\": \"compose\"", output
    assert_match "\"services\": 1", output
  end
end
