class GitTown < Formula
  desc "High-level command-line interface for Git"
  homepage "https://www.git-town.com/"
  url "https://github.com/git-town/git-town/archive/refs/tags/v24.3.0.tar.gz"
  sha256 "6ceaceef7fa5fb6df515de486fe5c534e71f1e0cfb94d54de6214c0ef2905a12"
  license "MIT"
  head "https://github.com/git-town/git-town.git", branch: "main"

  bottle do
    manifest_sha256 "87b119596e63861e79c85592a60480c75e87a2657dec61075a4c146fd8fa2088"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d11fe3a2936aa9a1c250be25c084199ce1b14dbfdac6c98d693956bd5fa6b1c6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d11fe3a2936aa9a1c250be25c084199ce1b14dbfdac6c98d693956bd5fa6b1c6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d11fe3a2936aa9a1c250be25c084199ce1b14dbfdac6c98d693956bd5fa6b1c6"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "20df70b14a3ea860a593c9ca03e753da12f98481b2ccddb9ba060c9c2549bea0"
    sha256 cellar: :any,                 x86_64_linux:      "103e66c6e83ed9f692c114f17c10dd98ba74a82eabccff3715ddd8c410a42bd2"
  end

  depends_on "go" => :build

  deny_network_access!

  def install
    ldflags = %W[
      -X github.com/git-town/git-town/v#{version.major}/src/cmd.version=v#{version}
      -X github.com/git-town/git-town/v#{version.major}/src/cmd.buildDate=#{time.strftime("%Y/%m/%d")}
    ]
    system "go", "build", *std_go_args(ldflags:)

    # Install shell completions
    generate_completions_from_executable(bin/"git-town", "completions")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/git-town -V")

    system "git", "init"
    touch "testing.txt"
    system "git", "add", "testing.txt"
    system "git", "commit", "-m", "Testing!"

    system bin/"git-town", "config"
  end
end
