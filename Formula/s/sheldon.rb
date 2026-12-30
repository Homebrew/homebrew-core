class Sheldon < Formula
  desc "Fast, configurable, shell plugin manager"
  homepage "https://sheldon.cli.rs"
  url "https://github.com/rossmacarthur/sheldon/archive/refs/tags/0.8.6.tar.gz"
  sha256 "125f84ee020b0801845b2a55b28049ca9b36fa54f0dc6b49abd3970c6f66498a"
  license any_of: ["Apache-2.0", "MIT"]
  revision 1
  head "https://github.com/rossmacarthur/sheldon.git", branch: "trunk"

  bottle do
    manifest_sha256 "c21196d550f0e6f596d8fc34f3a1a0d5f62505bd899e58d379452fdff3e9d338"
    sha256 cellar: :any, arm64_golden_gate: "8658755eca7c108ffb28d4a8e4e797cb329a387addf3e6d441d43ba01852468b"
    sha256 cellar: :any, arm64_tahoe:       "12ae645beac7f8618790f003876723f3d3ab3863e5af2f7099c066db7f937ed4"
    sha256 cellar: :any, arm64_sequoia:     "e92f02542632b64779bd62452a6ba94108bdb151f42d10ec98e760be996710d9"
    sha256 cellar: :any, arm64_linux:       "7ad0366e84e2fb66578643f103d6b671a527060beb439203ecc9d7d219a44614"
    sha256 cellar: :any, x86_64_linux:      "3442b750e1ead6b32a7a93c74925f27e773337145a5239245991e970d9ef0fc4"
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
