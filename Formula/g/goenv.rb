class Goenv < Formula
  desc "Go version management"
  homepage "https://github.com/go-nv/goenv"
  url "https://github.com/go-nv/goenv/archive/refs/tags/3.2.4.tar.gz"
  sha256 "17c9d570b33aeb15a242145fc258220f540e285704445c4a2551226dd1c9ae87"
  license "MIT"
  version_scheme 1
  # TODO: Uncomment when default branch is changed from 'master' to 'main'
  # head "https://github.com/go-nv/goenv.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "4f8ab001a113a24520afc3f6c73562e9d5220499ec90598237511ba1755e5d91"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "332bad84e836bd5dfc5281b417995110c6c8930cdc2b8362946b05872c5bb308"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "332bad84e836bd5dfc5281b417995110c6c8930cdc2b8362946b05872c5bb308"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "332bad84e836bd5dfc5281b417995110c6c8930cdc2b8362946b05872c5bb308"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "2f82885b1c03bd8f8618447eb67bf4cba28df1a46e837c4576b4bf0c20aac926"
    sha256 cellar: :any,                 x86_64_linux:      "dec9b112e1cda3288f79cdedac252036e09a696c7d83715d5219f2eaebb36677"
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
