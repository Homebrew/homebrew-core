class Witr < Formula
  desc "Why is this running?"
  homepage "https://github.com/pranshuparmar/witr"
  url "https://github.com/pranshuparmar/witr/archive/refs/tags/v0.6.0.tar.gz"
  sha256 "e4ad5586977cdf6889b6c6ca8f6e4277619be259babad64529820a795f6a7329"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "233aeeac390add1dcd9dd016c823d46503be84fb26c13aa260ffcd246ecb9bc6"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "30dab383d50aac8416c03fa61f6d004653caffce5fb0cb36b2e575b5f74c6bfa"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "30dab383d50aac8416c03fa61f6d004653caffce5fb0cb36b2e575b5f74c6bfa"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "30dab383d50aac8416c03fa61f6d004653caffce5fb0cb36b2e575b5f74c6bfa"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "9e275d3d120102cbc08b63661e73376655051eadd4c9c9c7f3ffd400e1745b0b"
    sha256 cellar: :any,                 x86_64_linux:      "691c5bd19ad657e5455e3b7263d52b141ff1abae19a1488a416ee6a70d4f1395"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.version=#{version} -X main.commit=#{tap.user} -X main.buildDate=#{time.iso8601}"), "./cmd/witr"
    generate_completions_from_executable(bin/"witr", "completion")
    man1.install "docs/cli/witr.1"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/witr --version")
    assert_match "process 99999999 does not exist", shell_output("#{bin}/witr --pid 99999999 2>&1", 2)
  end
end
