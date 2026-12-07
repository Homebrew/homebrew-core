class Netbird < Formula
  desc "Securely connects across any network with one identity-based platform"
  homepage "https://netbird.io"
  url "https://github.com/netbirdio/netbird/archive/refs/tags/v0.85.0.tar.gz"
  sha256 "3ba36721ce69ccba261ee0b977eb75e75536328dbfdf2d58c1cc8b1ecc7575f9"
  license "BSD-3-Clause"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "b25367140cebc42afd1e021b13bae7286817108a073c97a2dd144eb80dbc1c22"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f4458eb4fa03a74bec7b6fb878d76f4c9acba3329faedd78339774eaf68ba880"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f4458eb4fa03a74bec7b6fb878d76f4c9acba3329faedd78339774eaf68ba880"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f4458eb4fa03a74bec7b6fb878d76f4c9acba3329faedd78339774eaf68ba880"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "8ddc96d61082e197f03edcd4f4d7d444ed48a41c0182172feaa03aa9b58adab6"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "f97b438f5e69e6cacc0b02fc93e614733c2725369a1ce814e65ee0d21a87a824"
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
