class Descope < Formula
  desc "Command-line utility for performing common tasks on Descope projects"
  homepage "https://www.descope.com"
  url "https://github.com/descope/descopecli/archive/refs/tags/v0.9.0.tar.gz"
  sha256 "639297309521c669cac1b8f34d5cf50fadcbc44acb97a5aea9d5fdeb3beb89ee"
  license "MIT"
  head "https://github.com/descope/descopecli.git", branch: "main"

  bottle do
    manifest_sha256 "bd3ef244c959cdf01b9a18044c490b67fd93b25032e68fcb5ae41cf6292a773e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "489737648bd475088fdcce8404569e0e793b2e22c746270766cac063b427288e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "489737648bd475088fdcce8404569e0e793b2e22c746270766cac063b427288e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "489737648bd475088fdcce8404569e0e793b2e22c746270766cac063b427288e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "eba808ada4f69804e5932fd0f00050b9d24d1da18164765c33c884dd1bdfd16e"
    sha256 cellar: :any,                 x86_64_linux:      "10d0cf75cbb4289a62309b17517981347c8e753ac5ac37b367fd10f369649edf"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.version=#{version}")
    generate_completions_from_executable(bin/"descope", shell_parameter_format: :cobra)
  end

  test do
    assert_match "working with audit logs", shell_output("#{bin}/descope audit")
    assert_match "managing projects", shell_output("#{bin}/descope project")
    assert_match version.to_s, shell_output("#{bin}/descope --version")
  end
end
