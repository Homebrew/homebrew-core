class Scw < Formula
  desc "Command-line Interface for Scaleway"
  homepage "https://www.scaleway.com/en/cli/"
  url "https://github.com/scaleway/scaleway-cli/archive/refs/tags/v2.68.0.tar.gz"
  sha256 "ea7596d99884fc0b08859c6d60217f5f99242deb45dddecbc6402d5ab3e4fe20"
  license "Apache-2.0"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "d623e6e0505fdf195d66b1e65b98bb010a92c18f61d4fe525812df582aaffecb"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "04115104be53ed56d842ffef2bc9d1f6bd2102b0394bcf855b027fd2825b3cd4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "dc79d2eca01643126df80ffaa5f531b7d8a2d4e91fb98f946c5d92a7a5857304"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e89b55d32e9a6111cb2e0c92afba8ec549a7fd1788e1aedb29d11c5b61af7338"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "66f5dd2a61c9dfb9d62f24a97921df4e94dffb7be87e3b2e117fcfd17a278a5c"
    sha256 cellar: :any,                 x86_64_linux:      "411eec50ca2ee91cf2dd6c468fe9d232ae0d79817bcf3626d5f13a5a422b9671"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.Version=#{version}"), "./cmd/scw"

    generate_completions_from_executable(bin/"scw", "autocomplete", "script", shell_parameter_format: :none)
  end

  test do
    (testpath/"config.yaml").write ""
    output = shell_output("#{bin}/scw -c config.yaml config set access-key=SCWXXXXXXXXXXXXXXXXX")
    assert_match "✅ Successfully update config.", output
    assert_match "access_key: SCWXXXXXXXXXXXXXXXXX", File.read(testpath/"config.yaml")
  end
end
