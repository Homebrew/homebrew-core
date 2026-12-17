class Xk6 < Formula
  desc "Build k6 with extensions"
  homepage "https://k6.io"
  url "https://github.com/grafana/xk6/releases/download/v1.5.3/xk6_1.5.3_source.tar.gz"
  sha256 "9bed0f3ea070b25c24888d0174a42ec2a25b0d0e5d54b627c0e2347df63355d9"
  license "Apache-2.0"
  head "https://github.com/grafana/xk6.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "91ada495cc609433d375d623bf28320afa584dc4749073e99fb81b19c82c9f70"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a39ba4520bdf598d42a96474ff2f69e9f4bb01352ee2a9a59c455a4b87dfbf1b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a39ba4520bdf598d42a96474ff2f69e9f4bb01352ee2a9a59c455a4b87dfbf1b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a39ba4520bdf598d42a96474ff2f69e9f4bb01352ee2a9a59c455a4b87dfbf1b"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "5374355141828868034416d5f9cbccbb9d71a0232cf48d387e8d45c6948bc5fe"
    sha256 cellar: :any,                 x86_64_linux:      "f47fd1ab6afde898489acfee6b99924d86aa2c8a852572b025a31be2beb4ea25"
  end

  depends_on "go"
  depends_on "gosec"
  depends_on "govulncheck"

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X go.k6.io/xk6/internal/cmd.version=#{version}")
  end

  test do
    assert_match "xk6 version #{version}", shell_output("#{bin}/xk6 version")
    assert_match "xk6 has now produced a new k6 binary", shell_output("#{bin}/xk6 build")
    system bin/"xk6", "new", "github.com/grafana/xk6-testing"
    cd "xk6-testing" do
      system "git", "init"
      system "git", "add", "."
      system "git", "commit", "-m", "init commit"
      system "git", "tag", "v0.0.1"

      lint_output = shell_output("#{bin}/xk6 lint --disable=vulnerability")
      assert_match "✔ security", lint_output
      assert_match "✔ build", lint_output
    end
  end
end
