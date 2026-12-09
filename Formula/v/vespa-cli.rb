class VespaCli < Formula
  desc "Command-line tool for Vespa.ai"
  homepage "https://vespa.ai"
  url "https://github.com/vespa-engine/vespa/archive/refs/tags/v8.804.15.tar.gz"
  sha256 "385c4b3b677b2a1b0910e29757563f14ecdd9b837635a0188bedbdbd4e889bf6"
  license "Apache-2.0"

  livecheck do
    url :stable
    regex(/\D*?(\d+(?:\.\d+)+)(?:-\d+)?/i)
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "1e13b9c3cde3bc632616e3020129e2219f69dbb9d3ec78ce5e075b2ba531b66a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "04de386876d824f0d109b8d8f211db9ed9500b70ba4b563558f8234c6a85406d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9d734c84b7ec9a8abab2482b3b3d199f4a3d273b44921743855efd725f8cf7df"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9a8ff4195f08cb24681b142d10d9b0ffde725712c2bd3bead11b296f62d50372"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "50e962b4f698953f7afafb83898560e1910d796dadb3b8029defc5a43a0e8d04"
    sha256 cellar: :any,                 x86_64_linux:      "7ace5208ad3d3127ffb0950cac3b8a8fdf1d162b1ddfc74266b624752a2c46a7"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    cd "client/go" do
      system "go", "mod", "download"
    end
  end

  def install
    cd "client/go" do
      with_env(VERSION: version.to_s, PREFIX: prefix.to_s) do
        # The Makefile pins `GOTOOLCHAIN` to the `go.mod` toolchain, which would be downloaded
        system "make", "install", "manpages", "GOTOOLCHAIN=local"
      end
      generate_completions_from_executable(bin/"vespa", shell_parameter_format: :cobra)
    end
  end

  test do
    ENV["VESPA_CLI_HOME"] = testpath
    assert_match "Vespa CLI version #{version}", shell_output("#{bin}/vespa version")
    doc_id = "id:mynamespace:music::a-head-full-of-dreams"
    output = shell_output("#{bin}/vespa document get #{doc_id} 2>&1", 1)
    assert_match "Error: deployment not converged", output
    system bin/"vespa", "config", "set", "target", "cloud"
    assert_match "target = cloud", shell_output("#{bin}/vespa config get target")
  end
end
