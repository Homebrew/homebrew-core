class Biome < Formula
  desc "Toolchain of the web"
  homepage "https://biomejs.dev/"
  url "https://github.com/biomejs/biome/archive/refs/tags/@biomejs/biome@2.6.12.tar.gz"
  sha256 "cc09654435a55849d9852af815674501778fa4eb5616f464404ec70e6b537c1e"
  license any_of: ["Apache-2.0", "MIT"]
  head "https://github.com/biomejs/biome.git", branch: "main"

  livecheck do
    url :stable
    regex(%r{^@biomejs/biome@v?(\d+(?:\.\d+)+)$}i)
  end

  bottle do
    manifest_sha256 "6bcf856d276312f426f585945bd945e6d4e13de623249842b2fca3c5a63a9640"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "125fd3a71a11c8c6e326786c8ac6d366c1d72525baed1d7631e65ba769983a4d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5fc0a8449bf308da4f2bcac7f91c88333c9c4d658df3480a820fb611dfbb0d8f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "69b64e1cc2a5d912e47a59aef67fba1caba19dec721d175a9d4ec473c71acec7"
    sha256 cellar: :any,                 arm64_linux:       "a2fc1b4b9d4b1b0954404624a794445133935b61ec6427b448ef9dbd392d506c"
    sha256 cellar: :any,                 x86_64_linux:      "d4b3c240aae5271a6c6cdb98c0ba2bf55c6a1610eb2fbe13dd50315ebcd27e74"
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
