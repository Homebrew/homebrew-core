class Biome < Formula
  desc "Toolchain of the web"
  homepage "https://biomejs.dev/"
  url "https://github.com/biomejs/biome/archive/refs/tags/@biomejs/biome@2.6.10.tar.gz"
  sha256 "a506b66b050358b98cc55b1de030557a455d5fbd323c7fc82c9bd2a09607fff7"
  license any_of: ["Apache-2.0", "MIT"]
  head "https://github.com/biomejs/biome.git", branch: "main"

  livecheck do
    url :stable
    regex(%r{^@biomejs/biome@v?(\d+(?:\.\d+)+)$}i)
  end

  bottle do
    manifest_sha256 "a8154ca47606e8baa58cbebef9ff2cb57a799c4d568a416eea944d8d4407bbc1"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7f26693411a74e51d1718aac304090dc05db63333935b4142b84b75970c59512"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "71b3aa7a9e046601bb526ec7f07f593c87e2bf72a2d2a261d285be46a4419966"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "26b82cd1a99819058d30982481c4a3efbfddbd05ec380e9860e669dec991a832"
    sha256 cellar: :any,                 arm64_linux:       "44e40168feb052e3ac52c9db13acc823a50d29068bb2b0a0617fc9fc2480f397"
    sha256 cellar: :any,                 x86_64_linux:      "b0a4b1b09444a58efe8c47593c2942d8dcb666db2c5ec01bc2a551d0741011ab"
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
