class Netbird < Formula
  desc "Securely connects across any network with one identity-based platform"
  homepage "https://netbird.io"
  url "https://github.com/netbirdio/netbird/archive/refs/tags/v0.84.1.tar.gz"
  sha256 "57edadc2f5f05cf906bb2a8630ee04f5a59d918bd6ae73dde1f4e16fd4db8ff1"
  license "BSD-3-Clause"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "fbe8dc0aa628a0d9a2b1e2a6ff5abb917c82ebbb3a058a9e6715e28bda783210"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f6dc264ebabe239428734c9cc49e21c69fe4ee8bb04415ce25b4f9736e805cd1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f6dc264ebabe239428734c9cc49e21c69fe4ee8bb04415ce25b4f9736e805cd1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f6dc264ebabe239428734c9cc49e21c69fe4ee8bb04415ce25b4f9736e805cd1"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "88cc74c8268d4eccfcac6655135a81f1ab5f2f8be58ab938ea8ff0f5a7de0a72"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "6711282eca4ca15cef2aee24107f34ee9a9123c19b129e64e2a024a8c6eefc6a"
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
