class GitPkgsProxy < Formula
  desc "Lightweight caching proxy for package registries"
  homepage "https://github.com/git-pkgs/proxy"
  url "https://github.com/git-pkgs/proxy/archive/refs/tags/v0.13.1.tar.gz"
  sha256 "089cd0bb49a40e61d48826f40aa0723e9a1829cb9631c752a113fbc0d6548cee"
  license "GPL-3.0-or-later"
  head "https://github.com/git-pkgs/proxy.git", branch: "main"

  bottle do
    manifest_sha256 "2261ad2eef3dc893b3fcd8ab1421dc2b9aa761a77d3881a1000ef802a7c2d38c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c3242d9ac75a38707c6b284a43346f4895d7aa3e21533300e6a78497bc444584"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6a88c344afeaaa3a3ee0545ab6945cd99a2c6ef981892e9354e0ebc7d1fb56fb"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8b42110c80c3d1cd4afaba4240dd5d43a42c718696d76cbf388ff30f3078549e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "43ec95f6546c52ecdad2ff4d56688a23dde0e9c71086190d94eefe6d5d24d7fc"
    sha256 cellar: :any,                 x86_64_linux:      "cdfe89c4e1ca157c4c66fc53d73fbd8c5aded4e6b7a6ce2c8f4939a10248d38b"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X main.Version=#{version}
      -X main.Commit=#{tap.user}
    ]
    system "go", "build", *std_go_args(ldflags:, output: bin/"proxy"), "./cmd/proxy"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/proxy -version")

    output = shell_output("#{bin}/proxy stats 2>&1", 1)
    assert_match "database not found: ./cache/proxy.db", output
  end
end
