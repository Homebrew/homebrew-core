class LovableOj < Formula
  desc "Experimental next generation frontend tooling"
  homepage "https://github.com/lovablelabs/oj"
  url "https://github.com/lovablelabs/oj/archive/refs/tags/v0.5.6.tar.gz"
  sha256 "5132b29b2c5173ff7db10a3d5f5f99c74b796c18e12c0e3f17c413e2006c7755"
  license "MIT"
  head "https://github.com/lovablelabs/oj.git", branch: "main"

  bottle do
    manifest_sha256 "d36a45499c6ab0e54da838a0c7e656baf9d23581763b0b37478d412a74969ef9"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "0e603f01ab8b9ed837e4814f4d253a6eb245a236ae73f413f8b0e0fe1e91c5fa"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e02725eb197d40f9be9c7f11870b13541c185a08333032cc1ae677178297e642"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "aeeb342399b4a13894944c81ba49d1d38da20031733f8e7a655cbf9fcf30ca97"
    sha256 cellar: :any,                 arm64_linux:       "af6801dc809980191179e2ed2bfd79e36cab60aa7fbfc0436fca418fd73b1dea"
    sha256 cellar: :any,                 x86_64_linux:      "ab9e14cfbb5359d4592a9c10b814053832c21ac6fb2337cc40bfd2c698ba3869"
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
