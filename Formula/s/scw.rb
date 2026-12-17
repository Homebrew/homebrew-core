class Scw < Formula
  desc "Command-line Interface for Scaleway"
  homepage "https://www.scaleway.com/en/cli/"
  url "https://github.com/scaleway/scaleway-cli/archive/refs/tags/v2.69.0.tar.gz"
  sha256 "d20cc210488603147f7b1c1f5aec79e6ae56ef7533df88330d774f249c995f34"
  license "Apache-2.0"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "7f02f81d25c718cb4c491207aac5bf61f9f7cb4f7130d68b441edc26cd44e012"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8790011103a70a6eca2e38658878965e95f238bd65478880f6b5d12c85675730"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8771dbceea91f9e90fac226820d49b9151fa231cb8ef829d48894b6e79430dff"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7c764ec2a61140290f91b4cf305c9c62691cafe3bb5bec13decfe7b1db13e0b4"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "dde8fec01ce66ffb127550020b61f013d8afcc2612fef05679b02c28a6be7688"
    sha256 cellar: :any,                 x86_64_linux:      "70ad79ffc6fbb9403dfbce2d7a5c5391931890d1822f1f4c67377564e0f3a64f"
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
