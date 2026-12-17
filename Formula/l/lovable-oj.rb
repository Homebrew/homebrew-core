class LovableOj < Formula
  desc "Experimental next generation frontend tooling"
  homepage "https://github.com/lovablelabs/oj"
  url "https://github.com/lovablelabs/oj/archive/refs/tags/v0.5.19.tar.gz"
  sha256 "184ebd97e5e92b891affd123add87a4757fded5616710d554bb692b254e42624"
  license "MIT"
  head "https://github.com/lovablelabs/oj.git", branch: "main"

  bottle do
    manifest_sha256 "b03b583a8ae3b877f03c2af570b12ef80b490fd8825c3897baab0b6d14dd3088"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "36a88d183d44898b9730fa8ebdd301031ebb86f4ca03e26c786998cbbe9ae9f5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "576904dc224e69b9ed15504668e93c3a4b2b7d5c2cef2c9a5385c6c7a7f28b69"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c6c273c9b1de5e62ac9a5a2e550e944c9a74d2748815749bec327bc073df2df6"
    sha256 cellar: :any,                 arm64_linux:       "18496e118601bfe3d0f365179a678d2a5c228dd249da803678e85afbb75f83d3"
    sha256 cellar: :any,                 x86_64_linux:      "b79655e0590b479ab44ef7ae8bced86d8fef5dc64f2f9871732582949042d5e8"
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
