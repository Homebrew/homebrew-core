class Mlc < Formula
  desc "Check for broken links in markup files"
  homepage "https://github.com/becheran/mlc"
  url "https://github.com/becheran/mlc/archive/refs/tags/v2.0.0.tar.gz"
  sha256 "8bc7bccdbbb83d52da3df3f5865211fe7c93cefb2cc1c1ec549909a637b4dddf"
  license "MIT"
  head "https://github.com/becheran/mlc.git", branch: "master"

  bottle do
    rebuild 1
    manifest_sha256 "0f755b53603825f0c0119cf9784d5661dbb8665b26c2c9b371175695708541b1"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "5fdcde8e80fd895b80cecb5328df5a16924c4d08516519ab7ce93d001b8b0388"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "17fcb59d6aaa0be1ceee06b167d2720780ae9867ddc28da2857f829844e1f3c7"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6918754ced6525a4ef64c5a567d8012e31148d9cc3f079e72a0584570dd13dc9"
    sha256 cellar: :any,                 arm64_linux:       "3d59f67a9c6f3155c647ec510980b4c6fa41223d08ad9fe1287f5986483ec1e8"
    sha256 cellar: :any,                 x86_64_linux:      "d06c45f35a73346d265f80f88f4c03367b1f9eca23059cf61918bfa26dad2b3e"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  on_linux do
    depends_on "openssl@4"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    # Explicitly set linker to avoid Cargo defaulting to
    # incorrect or outdated linker (e.g. x86_64-apple-darwin14-clang)
    ENV.append_to_rustflags "-C linker=#{ENV.cc}"

    ENV["OPENSSL_DIR"] = formula_opt_prefix("openssl@4")

    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/mlc --version")

    (testpath/"test.md").write <<~MARKDOWN
      This link is valid: [test2](test2.md)
    MARKDOWN

    (testpath/"test2.md").write <<~MARKDOWN
      This link is not valid: [test3](test3.md)
    MARKDOWN

    assert_match(/OK\s+1\nSkipped\s+0\nWarnings\s+0\nErrors\s+0/, shell_output("#{bin}/mlc #{testpath}/test.md"))
    assert_match(/OK\s+1\nSkipped\s+0\nWarnings\s+0\nErrors\s+1/, shell_output("#{bin}/mlc .", 1))
  end
end
