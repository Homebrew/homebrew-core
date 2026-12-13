class K0sctl < Formula
  desc "Bootstrapping and management tool for k0s clusters"
  homepage "https://github.com/k0sproject/k0sctl"
  url "https://github.com/k0sproject/k0sctl/archive/refs/tags/v0.35.0.tar.gz"
  sha256 "3080fb4740dd54e9343535cd78753811f10d37ce31173fd965b71340f74b7dcf"
  license "Apache-2.0"
  head "https://github.com/k0sproject/k0sctl.git", branch: "main"

  bottle do
    manifest_sha256 "cc65ec50fd5fe905fa5ba7e4a96f3880011bd9f2a435c3dfe605f24a1402a0bc"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e611a56db33dc8664171ab9138c1010035800cc7c8b2796df822cfbeee0e69b8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e611a56db33dc8664171ab9138c1010035800cc7c8b2796df822cfbeee0e69b8"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e611a56db33dc8664171ab9138c1010035800cc7c8b2796df822cfbeee0e69b8"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "fc6715b1b2a327c27f4aa80a18cc0ed40bb946faa9933bedf3f7bb74f75fd041"
    sha256 cellar: :any,                 x86_64_linux:      "09f26551978c6f8d02c826d0af4bd1156b687a92d15f0cc29efbcd26e2f4233d"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    inreplace "version/version.go", "Version = versioninfo.Version", "Version = \"v#{version}\"" if build.stable?

    ldflags = %W[
      -X github.com/k0sproject/k0sctl/version.Environment=production
      -X github.com/carlmjohnson/versioninfo.Revision=#{tap.user}
      -X github.com/carlmjohnson/versioninfo.Version=v#{version}
    ]
    system "go", "build", *std_go_args(ldflags:)

    generate_completions_from_executable(bin/"k0sctl", "completion", "--shell")
  end

  test do
    assert_match "version: v#{version}", shell_output("#{bin}/k0sctl version")

    output = shell_output("#{bin}/k0sctl init")
    assert_match "apiVersion: k0sctl.k0sproject.io/v1beta1", output

    output = shell_output("#{bin}/k0sctl init --cluster-name brew-test")
    assert_match "name: brew-test", output
  end
end
