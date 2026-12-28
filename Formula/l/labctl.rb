class Labctl < Formula
  desc "CLI tool for interacting with iximiuz labs and playgrounds"
  homepage "https://labs.iximiuz.com/playgrounds"
  url "https://github.com/iximiuz/labctl/archive/refs/tags/v0.1.127.tar.gz"
  sha256 "3f87469ed2c3f8bde6374e21e053b14b50017c655178e2be14f5a7d23965a2bf"
  license "Apache-2.0"

  bottle do
    rebuild 1
    manifest_sha256 "2f6533661f31a83929676add2bdb5478810c91c303d4b36d66e4a21ff5dcdcd6"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c13a143516f221dabf8d184f308412675c4b33a660b5e46b6f449e250f3590fc"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c13a143516f221dabf8d184f308412675c4b33a660b5e46b6f449e250f3590fc"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c13a143516f221dabf8d184f308412675c4b33a660b5e46b6f449e250f3590fc"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "72ecaf81ba8446376124d9cddce1aa64816a8b8658276c0232066fd5329793cb"
    sha256 cellar: :any,                 x86_64_linux:      "6e67cd39e99a628c42e9428dcaebe8a4092869292edafee8fdcf108e420a8c3b"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X main.version=#{version}
      -X main.commit=#{tap.user}
      -X main.date=#{time.iso8601}
    ]
    system "go", "build", *std_go_args(ldflags:)
    generate_completions_from_executable(bin/"labctl", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/labctl --version")

    assert_match "Not logged in.", shell_output("#{bin}/labctl auth whoami 2>&1")
    assert_match "authentication required.", shell_output("#{bin}/labctl playground list 2>&1", 1)
  end
end
