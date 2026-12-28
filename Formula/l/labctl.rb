class Labctl < Formula
  desc "CLI tool for interacting with iximiuz labs and playgrounds"
  homepage "https://labs.iximiuz.com/playgrounds"
  url "https://github.com/iximiuz/labctl/archive/refs/tags/v0.1.127.tar.gz"
  sha256 "3f87469ed2c3f8bde6374e21e053b14b50017c655178e2be14f5a7d23965a2bf"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "2a8065ed7e99ccfb8cdca819d6e6cba7a59f5b7525db774483809b22c1d357f9"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "fd475a02bea0a31697d4b95c17cf20abfaa13dcfb1cae5462401776134994f74"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "fd475a02bea0a31697d4b95c17cf20abfaa13dcfb1cae5462401776134994f74"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "fd475a02bea0a31697d4b95c17cf20abfaa13dcfb1cae5462401776134994f74"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "d35b8b7cdfc2373d87827487dcb544edcc8dfb1d8d7016b7930c6bc7db8ca27f"
    sha256 cellar: :any,                 x86_64_linux:      "660832257e867273b14e77d25ac2881c5c8f68c633a191c1c0b79389a09d80c9"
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
