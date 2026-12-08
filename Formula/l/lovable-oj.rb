class LovableOj < Formula
  desc "Experimental next generation frontend tooling"
  homepage "https://github.com/lovablelabs/oj"
  url "https://github.com/lovablelabs/oj/archive/refs/tags/v0.5.7.tar.gz"
  sha256 "a2da7e6949c216e25375ad5f13f84ea07e48d5a7349aeb98cb413b49cb7cd911"
  license "MIT"
  head "https://github.com/lovablelabs/oj.git", branch: "main"

  bottle do
    manifest_sha256 "e0d8178f87baf7d0b003324a131fda1ba1fdfcf488cd2fe488028a9ddca7d920"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f738c8aee6b80e26f735790cd4ba335ec777380c612f64a4ffa6ccb8aebabd6b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "513f7fb7396db75cb63735758efd9d03e384c098990fdc5900cfd1728cd91c55"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e89cf437ad3bab568504926771d309ce4ff905e47c5e566089c088d82321a555"
    sha256 cellar: :any,                 arm64_linux:       "34a9a161b27f6e688877ceafcf843243adc602683febdaa01c86b2f4f7ae7e5d"
    sha256 cellar: :any,                 x86_64_linux:      "1913889cc7a9512f0d23668c8174f45bea7a93feea1b7fa630a351f6343ec04a"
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
