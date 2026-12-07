class Labctl < Formula
  desc "CLI tool for interacting with iximiuz labs and playgrounds"
  homepage "https://labs.iximiuz.com/playgrounds"
  url "https://github.com/iximiuz/labctl/archive/refs/tags/v0.1.119.tar.gz"
  sha256 "7c76246068d704f55827a82fcccfcdc9f587daff3fbd41612db34d06afe6593a"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "e554e90cd765222247b4106c02b058392bd3e0dc6c7af0e24ded65c8ac88620c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9461a2fe1df802168ba4ca1d902eb5f6187ace3974011d4bc60c033c2f189ec0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9461a2fe1df802168ba4ca1d902eb5f6187ace3974011d4bc60c033c2f189ec0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9461a2fe1df802168ba4ca1d902eb5f6187ace3974011d4bc60c033c2f189ec0"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "db99c59b210c91daba4ba2fcd88a6f5bd807b84dffada3e1ad3f4392c71caf3f"
    sha256 cellar: :any,                 x86_64_linux:      "e1a69f85a66bed922baa85f85da49d86c0cb1fbfcc24e7a7ba91b13de50edfe8"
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
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/labctl --version")

    assert_match "Not logged in.", shell_output("#{bin}/labctl auth whoami 2>&1")
    assert_match "authentication required.", shell_output("#{bin}/labctl playground list 2>&1", 1)
  end
end
