class Sheldon < Formula
  desc "Fast, configurable, shell plugin manager"
  homepage "https://sheldon.cli.rs"
  url "https://github.com/rossmacarthur/sheldon/archive/refs/tags/0.8.6.tar.gz"
  sha256 "125f84ee020b0801845b2a55b28049ca9b36fa54f0dc6b49abd3970c6f66498a"
  license any_of: ["Apache-2.0", "MIT"]
  revision 1
  head "https://github.com/rossmacarthur/sheldon.git", branch: "trunk"

  bottle do
    manifest_sha256 "945604340d0a3fc5db7bbd66effc11d850c6e992f89e5f422d2846d5217e6610"
    sha256 cellar: :any, arm64_golden_gate: "017709a7c956508c294ec350219f1011f36ec571f680a907a193d8121b21d41d"
    sha256 cellar: :any, arm64_tahoe:       "18ab771fc9e241497734d50929ee2efb44f3d7b432dcb053f7c858f8d90a2b7d"
    sha256 cellar: :any, arm64_sequoia:     "e6326b0108cb63f81ecb3ca6f763838101fc56f048538dbde7c4b7e694036a33"
    sha256 cellar: :any, arm64_linux:       "982e0013f722a38d1808f95b548901040fa85931acb00e96b6c8f6c3e5f6ca1b"
    sha256 cellar: :any, x86_64_linux:      "fcb2197587bc82de863e61763bc478a8d6053f824f75b8494642949488557fb3"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "libgit2"
  depends_on "libssh2"
  depends_on "openssl@4"

  # curl-config on ventura builds do not report http2 feature,
  # see discussions in https://github.com/Homebrew/homebrew-core/pull/197727
  # FIXME: We should be able to use macOS curl on Ventura, but `curl-config` is broken.
  uses_from_macos "curl", since: :sonoma

  # Support libgit2 2.0
  patch do
    url "https://github.com/rossmacarthur/sheldon/commit/676887d5db3f3dc674105870d70a80b722f372f2.patch?full_index=1"
    sha256 "e33479e99332e226a3c1548c3ec842a7fe9cb589b03252db9accd440ea26325c"
    type :unofficial
    resolves "https://github.com/rossmacarthur/sheldon/pull/206"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["LIBGIT2_NO_VENDOR"] = "1"
    ENV["LIBSSH2_SYS_USE_PKG_CONFIG"] = "1"
    # Ensure the correct `openssl` will be picked up.
    ENV["OPENSSL_DIR"] = dep("openssl").opt_prefix

    system "cargo", "install", "--no-default-features", *std_cargo_args

    bash_completion.install "completions/sheldon.bash" => "sheldon"
    zsh_completion.install "completions/sheldon.zsh" => "_sheldon"
  end

  test do
    require "utils/linkage"

    touch testpath/"plugins.toml"
    system bin/"sheldon", "--config-dir", testpath, "--data-dir", testpath, "lock"
    assert_path_exists testpath/"plugins.lock"

    libraries = [
      formula_opt_lib("libssh2")/shared_library("libssh2"),
      dep("libgit2").opt_lib/shared_library("libgit2"),
      dep("openssl").opt_lib/shared_library("libssl"),
      dep("openssl").opt_lib/shared_library("libcrypto"),
    ]
    libraries << (formula_opt_lib("curl")/shared_library("libcurl")) if OS.linux?

    libraries.each do |library|
      assert Utils.binary_linked_to_library?(bin/"sheldon", library),
             "No linkage with #{library.basename}! Cargo is likely using a vendored version."
    end
  end
end
