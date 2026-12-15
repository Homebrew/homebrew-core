class LovableOj < Formula
  desc "Experimental next generation frontend tooling"
  homepage "https://github.com/lovablelabs/oj"
  url "https://github.com/lovablelabs/oj/archive/refs/tags/v0.5.16.tar.gz"
  sha256 "7ff12b5ca3a61af9a1254b5b022c648f4838db0771bfa74580cd8eba71725ecf"
  license "MIT"
  head "https://github.com/lovablelabs/oj.git", branch: "main"

  bottle do
    manifest_sha256 "efeea6e08000c54a9fc244033b188eac0d293393dc16850db94e1bc9a801cb5c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "586b6ec2bc92721b506af45735082dfc148563c4777d964682543ef09a507f9a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "616c42189a0612f998df526529635760cbe5c76395acdec0ed858cca2290a9c0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "99163ac033b9e80699493b891ee455beb7bb107068acd904427ccd55a13f0b5d"
    sha256 cellar: :any,                 arm64_linux:       "5bf878b25fce82b3e91d435380ef782fce0c9671cfd860c1690531a967614cef"
    sha256 cellar: :any,                 x86_64_linux:      "679aab1d598d77200b422186590f638b1923ab274ed57290517eff82ca0a5091"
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
