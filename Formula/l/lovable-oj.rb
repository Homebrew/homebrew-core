class LovableOj < Formula
  desc "Experimental next generation frontend tooling"
  homepage "https://github.com/lovablelabs/oj"
  url "https://github.com/lovablelabs/oj/archive/refs/tags/v0.5.5.tar.gz"
  sha256 "b3fec6c0d77ebb0aa26e44ef2651884c49d6f81e6c2421591a4f9715e2e9c022"
  license "MIT"
  head "https://github.com/lovablelabs/oj.git", branch: "main"

  bottle do
    manifest_sha256 "c12b1941a6d1a3a087fb14b317cc6b83aee4ffa7b31b752f02d07b6cc577906c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e60b4959fa750a03055a52cd9e89aac9449cfc6bd22471cbfd1a4243ee40c055"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0cf1a98d772eee9657753005e5fbf193dc216201ecddbdddbc2e9456afff3de6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ed52c54dcdfe245da627a873d5b7969a9de6a4ad81a5cceccf8514f7301b24d0"
    sha256 cellar: :any,                 arm64_linux:       "3f9d710226f538b1c3d75894737bbc1cdacc5d5648d99c62dc29ae3c10fcfac8"
    sha256 cellar: :any,                 x86_64_linux:      "0ae1b0d56563a2adb2e59a4241d1a59995462f6b863a77121a4771794380fa2b"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  uses_from_macos "llvm" => :build # for libclang

  on_linux do
    depends_on "zlib-ng-compat"
  end

  # `v8` crate downloads binaries at build-time
  allow_network_access! :build

  def install
    # Work around SIGKILL on arm64 linux runner from fat LTO
    github_arm64_linux = OS.linux? && Hardware::CPU.arm? &&
                         ENV["HOMEBREW_GITHUB_ACTIONS"].present? &&
                         ENV["GITHUB_ACTIONS_HOMEBREW_SELF_HOSTED"].blank?
    ENV["CARGO_PROFILE_RELEASE_LTO"] = "thin" if github_arm64_linux
    ENV["LIBCLANG_PATH"] = formula_opt_lib("llvm") if OS.linux?

    system "cargo", "install", *std_cargo_args(path: "crates/oj")
  end

  test do
    (testpath/"index.html").write <<~HTML
      <!doctype html>
      <div id="app"></div>
      <script type="module" src="/src/main.js"></script>
    HTML
    (testpath/"src/main.js").write <<~JS
      document.getElementById("app").textContent = "hello " + "oj";
    JS

    assert_match version.to_s, shell_output("#{bin}/oj --version")
    system bin/"oj", "build"
    assert_match "hello oj", (testpath/"dist/assets").glob("*.js").map(&:read).join
  end
end
