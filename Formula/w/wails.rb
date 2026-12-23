class Wails < Formula
  desc "Create beautiful applications using Go"
  homepage "https://wails.io"
  url "https://github.com/wailsapp/wails/archive/refs/tags/v3.2.0.tar.gz"
  sha256 "85e008bcdd95e19ab0ce71ce6a0dd97a7850aa9ff403e3a0efd6f8cd8c0e8786"
  license "MIT"
  head "https://github.com/wailsapp/wails.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(:?\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "d63c438ff2b73633de7f1a5002c2875587fa00c4b114f6b4143f78ba81eef173"
    sha256                               arm64_golden_gate: "b73ecc1c86da47dcff7465198790ebf7efd09309393ab5fd93ae116faf787240"
    sha256                               arm64_tahoe:       "c342780dc240d8d37b9f2360eb0c3f2cd6564833db41729e6bec44d6a5bc8828"
    sha256                               arm64_sequoia:     "79c4ad7b5d8fa054525ada6ecea413e49f206ca4dc41dab3511dd17e7ff680de"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "a8c7e6c965e4c21cd35d69f2a7b044932e2c45837694c0c8819a34c7974c5c61"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "5da8999e63ca72065a167f51255cfd2e8056075305ccf1e2eaa6da1514a12559"
  end

  depends_on "go"

  # Test scaffolds a project, which downloads Go modules
  allow_network_access! :test

  def fetch
    cd "v3" do
      system "go", "mod", "download"
    end
  end

  def install
    # Disable modules that require GTK
    ENV["CGO_ENABLED"] = "0" if OS.linux?
    cd "v3" do
      system "go", "build", *std_go_args, "./cmd/wails3"
    end
  end

  test do
    ENV["NO_COLOR"] = "1"

    output = shell_output("#{bin}/wails init -n brewtest 2>&1")
    assert_match(/Name\s+brewtest/, output)
    assert_match(/Framework\s+Vanilla/, output)

    assert_path_exists testpath/"brewtest/go.mod"
    assert_match 'APP_NAME: "brewtest"', (testpath/"brewtest/Taskfile.yml").read

    assert_match version.to_s, shell_output("#{bin}/wails version 2>&1")
  end
end
