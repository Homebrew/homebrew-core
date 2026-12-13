class Biome < Formula
  desc "Toolchain of the web"
  homepage "https://biomejs.dev/"
  url "https://github.com/biomejs/biome/archive/refs/tags/@biomejs/biome@2.6.11.tar.gz"
  sha256 "2d995b1295949c52e2de7dff7f7f0dc7e2d2300c8cd1457d59deb3b4456a193a"
  license any_of: ["Apache-2.0", "MIT"]
  head "https://github.com/biomejs/biome.git", branch: "main"

  livecheck do
    url :stable
    regex(%r{^@biomejs/biome@v?(\d+(?:\.\d+)+)$}i)
  end

  bottle do
    manifest_sha256 "4e66417ae491d7e4bb53506ae1f153188adedad0493168d7cf7ccc79cd567ac6"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f5c2e604aafaad8a9d21daf4632afca92f2c4e690e2aa9bea48fbd453c0c0301"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "413c76995d517f8ecc73b5d797b65fdf6c1b5662b6468160bcb04e8b7155c425"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "197924b4af5de942b507aee3302008d27f13168b2bc7949ec5e5e2f61c4bcf80"
    sha256 cellar: :any,                 arm64_linux:       "52052fd47e219a715786caa9ffad64b1caa1d8d124d6b959252ff07cc7005757"
    sha256 cellar: :any,                 x86_64_linux:      "0121bc5ab4f2363dc5b49bde77c8a5601f00b65b7b0a201d2260a12405a3531d"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    # Work around SIGKILL on arm64 linux runner from fat LTO
    github_arm64_linux = OS.linux? && Hardware::CPU.arm? &&
                         ENV["HOMEBREW_GITHUB_ACTIONS"].present? &&
                         ENV["GITHUB_ACTIONS_HOMEBREW_SELF_HOSTED"].blank?
    # Use thin LTO on macOS to reduce build time.
    ENV["CARGO_PROFILE_RELEASE_LTO"] = "thin" if OS.mac? || github_arm64_linux
    ENV["BIOME_VERSION"] = version.to_s
    system "cargo", "install", *std_cargo_args(path: "crates/biome_cli")
  end

  test do
    (testpath/"test.js").write("const x = 1")
    system bin/"biome", "format", "--semicolons=always", "--write", testpath/"test.js"
    assert_match "const x = 1;", (testpath/"test.js").read

    assert_match version.to_s, shell_output("#{bin}/biome --version")
  end
end
