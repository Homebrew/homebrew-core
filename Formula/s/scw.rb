class Scw < Formula
  desc "Command-line Interface for Scaleway"
  homepage "https://www.scaleway.com/en/cli/"
  url "https://github.com/scaleway/scaleway-cli/archive/refs/tags/v2.70.0.tar.gz"
  sha256 "d9b8b0925a0018fd1ef1f377d3a2641d2216150bdc5ac02adf1dd2cfdb783569"
  license "Apache-2.0"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "07438e4db2a82a394df7e94289652e48da154f1072fbfb4061d9c5039fe15a44"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "36a77b4eb46e83d1488ca6b059bf1aaed5a5c5e823c458e850600117528d6c0f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "36a77b4eb46e83d1488ca6b059bf1aaed5a5c5e823c458e850600117528d6c0f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "36a77b4eb46e83d1488ca6b059bf1aaed5a5c5e823c458e850600117528d6c0f"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "e5810dd1ea4244b7be2db01abbdb8a717439d08f4d1856b9f0729b4a8299d3e6"
    sha256 cellar: :any,                 x86_64_linux:      "fd1bd9c1458f517a062c60e839da1bd05465b638bfebeb1525edfe0645132e8f"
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
