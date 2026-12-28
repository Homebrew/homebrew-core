class Mactop < Formula
  desc "Apple Silicon Monitor Top written in Go Lang"
  homepage "https://github.com/metaspartan/mactop"
  url "https://github.com/metaspartan/mactop/archive/refs/tags/v2.1.8.tar.gz"
  sha256 "9b833a4eb2c566031df781c079d63ebaaf0e7f97187ab1a283a791a5fd5683db"
  license "MIT"
  head "https://github.com/metaspartan/mactop.git", branch: "main"

  bottle do
    manifest_sha256 "5e44702f867f4b33823af60ad1908e8214050424851df482fef39e1fa9f310e4"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "5267198b373befe93d6662b745c09f47d351f74a40b2193ca9187606eb09d703"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d4f49f4ad9ebc80fc358a5a2bf212fb4f3febe0594160898affb21b43b5fd62d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6623afd7b760dd10f55360cb1afaf103659d40a1595e4bb778e47547b6b251fd"
  end

  depends_on "go" => :build
  depends_on arch: :arm64
  depends_on :macos

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args
  end

  service do
    run [opt_bin/"mactop", "-p", "9101", "--headless"]
    keep_alive true
    log_path var/"log/mactop.log"
    error_log_path var/"log/mactop.error.log"
    process_type :background
    nice 10
  end

  test do
    test_input = "This is a test input for brew"
    assert_match "Test input received: #{test_input}", shell_output("#{bin}/mactop --test '#{test_input}'")
  end
end
