class Netbird < Formula
  desc "Securely connects across any network with one identity-based platform"
  homepage "https://netbird.io"
  url "https://github.com/netbirdio/netbird/archive/refs/tags/v0.86.0.tar.gz"
  sha256 "85ae6800b03b1229cb1d9e5991f8bf1b47a1d35300b341dbd0ca585ad9b9c6a0"
  license "BSD-3-Clause"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "4a8cb03f48decfdce6196da9c350ecdf2e51b87a247bedaf5315fd7a00f617bc"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "6f20295f470a367a2a38e4f0ec3f7cfee8e6f664eab412543169840d7b2639c1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6f20295f470a367a2a38e4f0ec3f7cfee8e6f664eab412543169840d7b2639c1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6f20295f470a367a2a38e4f0ec3f7cfee8e6f664eab412543169840d7b2639c1"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "712dfd3a419b6ad9628c585ea2f1d186ffaa3ee87d40224e9d5183635251e1b5"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "7e68b12e17b0095c0f18181378045f297ab84de010a203d23e7b69c15e1a2c29"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "0"
    ldflags = %W[
      -X github.com/netbirdio/netbird/version.version=#{version}
      -X main.commit=NONE
      -X main.date=#{time.iso8601}
      -X main.builtBy=#{tap.user}
    ]
    system "go", "build", *std_go_args(ldflags:), "./client"
    generate_completions_from_executable(bin/"netbird", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/netbird version")
    status_output = shell_output("#{bin}/netbird status --daemon-addr unix://#{testpath}/netbird.sock 2>&1", 1)
    assert_match "failed to connect to {Addr: \"#{testpath}/netbird.sock\"", status_output
  end
end
