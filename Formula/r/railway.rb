class Railway < Formula
  desc "Develop and deploy code with zero configuration"
  homepage "https://railway.com/"
  url "https://github.com/railwayapp/cli/archive/refs/tags/v5.88.0.tar.gz"
  sha256 "ca63e225acad2932baf086f53259a85d51a9d41871dfd5ee6b68cc71472c1dfc"
  license "MIT"
  head "https://github.com/railwayapp/cli.git", branch: "master"

  bottle do
    manifest_sha256 "a797b111fd247853a60e59cc76ae3410b8beeb691f927c8526043f2862bf66c0"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1af7ac21918851da6dfedaf0d8214df0926c286aaefa110ab7218741b0dd195b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "34db7bece2ba9286270434650853b8a8aaa3efa13e1f9bf5b35bcd18fa52e718"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "dba1c4a1d7c22a9e7d557a188163aba68a038766bab1ccf75f55009c1b5401fe"
    sha256 cellar: :any,                 arm64_linux:       "aaad17369e573338578f03bbd0c2ac9c947158ffa8139d4b9602ffd61e14c4a8"
    sha256 cellar: :any,                 x86_64_linux:      "c9e153ea7ea9fcba28fc51b33702213b1f2761cd05c14da5a237328d11ded514"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args

    generate_completions_from_executable(bin/"railway", "completion")
  end

  test do
    output = shell_output("#{bin}/railway init 2>&1", 1).chomp
    assert_match "Unauthorized. Please login with `railway login`", output

    assert_equal "railway #{version}", shell_output("#{bin}/railway --version").strip
  end
end
