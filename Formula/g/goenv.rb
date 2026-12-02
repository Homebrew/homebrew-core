class Goenv < Formula
  desc "Go version management"
  homepage "https://github.com/go-nv/goenv"
  url "https://github.com/go-nv/goenv/archive/refs/tags/3.2.3.tar.gz"
  sha256 "8d389babcbe2f24d84996b3f2ec613c3cf0cf06654db59b7066705c3441f5056"
  license "MIT"
  version_scheme 1
  # TODO: Uncomment when default branch is changed from 'master' to 'main'
  # head "https://github.com/go-nv/goenv.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "aefa4b0c98b4264fb2c42e36b3ed648caff1c2342899033bb18c1e91631e0083"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1405930ab4cb53c47c82a93b7ffab29bb05905ca9b077b0f7eec3c0eaa5bdffc"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "1405930ab4cb53c47c82a93b7ffab29bb05905ca9b077b0f7eec3c0eaa5bdffc"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "1405930ab4cb53c47c82a93b7ffab29bb05905ca9b077b0f7eec3c0eaa5bdffc"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "eb52a47a75ca2872c2958b0fda6174977292033e90477fcf72792f718485f4d5"
    sha256 cellar: :any,                 x86_64_linux:      "271ad5dc89bd2aa9018e853aefc47164c203f580625efc576ede6aca08da600f"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    build_user = tap&.user || "homebrew"
    ldflags = %W[
      -X main.version=#{version}
      -X main.commit=#{build_user}
      -X main.buildTime=#{time.iso8601}
    ]
    system "go", "build", *std_go_args(ldflags:, output: bin/"goenv")
  end

  def caveats
    <<~EOS
      If you are upgrading from goenv v2, you may need to remove the stale shim:
        rm -f "${GOENV_ROOT:-$HOME/.goenv}/shims/goenv"
    EOS
  end

  test do
    ENV["GOENV_ROOT"] = testpath/".goenv"

    output = shell_output("#{bin}/goenv root")
    assert_equal testpath/".goenv", Pathname(output.chomp)
  end
end
