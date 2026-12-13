class Netbird < Formula
  desc "Securely connects across any network with one identity-based platform"
  homepage "https://netbird.io"
  url "https://github.com/netbirdio/netbird/archive/refs/tags/v0.85.1.tar.gz"
  sha256 "e4c124d1c9f3625cdb6606bb682a428cb14c1e216024588e9255b388a67fdb70"
  license "BSD-3-Clause"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "ea5d4b11c686da623d10ceba1e96490b1b6bc90466a7d450ccdb1671b36c32bb"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "bedeee05ce75966b12c89a1344286cf5ff8ae98b702ee592e8e865f425b2614c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "bedeee05ce75966b12c89a1344286cf5ff8ae98b702ee592e8e865f425b2614c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "bedeee05ce75966b12c89a1344286cf5ff8ae98b702ee592e8e865f425b2614c"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "78c63dea9eae641d53209789532dc95d3988079691fc97abec6b2e20d6a744e1"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "c48e2f9b2bc1058fbda1789ba606d39b218e0826b36300f427f15de217042515"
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
