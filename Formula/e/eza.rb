class Eza < Formula
  desc "Modern, maintained replacement for ls"
  homepage "https://eza.rocks"
  url "https://github.com/eza-community/eza/archive/refs/tags/v0.23.5.tar.gz"
  sha256 "bbf179f2611c904014431740b559e8055276c12fcf978a7e31c271663548337f"
  license "EUPL-1.2"
  revision 1
  head "https://github.com/eza-community/eza.git", branch: "main"

  bottle do
    manifest_sha256 "a863ffeccb15ae54a2490e563398d83613ecb59d2875322618eb377246895f68"
    sha256 cellar: :any, arm64_golden_gate: "21da7cd1945557d95f75690e2772dd19da5ef6313eba6ae2af515c6993ecd904"
    sha256 cellar: :any, arm64_tahoe:       "bcf7caa122664c7bda736d98a0f5d3dc49e9516027eae01cfd23ca5afbdae37c"
    sha256 cellar: :any, arm64_sequoia:     "2828a86155cabd1bd543ea5b2f7d74cd1061ddad9d0ad15e0a90eda24032300c"
    sha256 cellar: :any, arm64_linux:       "148b45ff2febccd5b6dd76f06057d343c1ba67fb0bddb19bb1f5ee95c1887e1b"
    sha256 cellar: :any, x86_64_linux:      "ae17e0d85d466cf5f0e8fb9237b87f78ba13c01d9a25bffa82f2b052bf941aaa"
  end

  depends_on "pandoc" => :build
  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "libgit2"

  # Support libgit2 2.0
  patch do
    url "https://github.com/eza-community/eza/commit/7925e47bd46598ed71a5d516d8264d0086f3d830.patch?full_index=1"
    sha256 "7e96fc610b4052edea1a63c962dc1f415c7730b3a943f7c3e17dedb1fe1b7f11"
    type :unofficial
    resolves "https://github.com/eza-community/eza/pull/2024"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["LIBGIT2_NO_VENDOR"] = "1"

    system "cargo", "install", *std_cargo_args

    bash_completion.install "completions/bash/eza"
    fish_completion.install "completions/fish/eza.fish"
    zsh_completion.install  "completions/zsh/_eza"

    args = %w[
      --standalone
      --from=markdown
      --to=man
    ]
    system "pandoc", *args, "man/eza.1.md", "-o", "eza.1"
    system "pandoc", *args, "man/eza_colors.5.md", "-o", "eza_colors.5"
    system "pandoc", *args, "man/eza_colors-explanation.5.md", "-o", "eza_colors-explanation.5"

    man1.install buildpath.glob("*.1")
    man5.install buildpath.glob("*.5")
  end

  test do
    testfile = "test.txt"
    touch testfile
    # `eza` is broken when not passed a file or directory name.
    # https://github.com/eza-community/eza/issues/1568
    assert_match testfile, shell_output("#{bin}/eza #{testpath}")

    # Test git integration
    flags = "--long --git --no-permissions --no-filesize --no-user --no-time --color=never"
    eza_output = proc { shell_output("#{bin}/eza #{flags} #{testpath}").lines.grep(/#{testfile}/).first.split.first }
    system "git", "init"
    assert_equal "-N", eza_output.call
    system "git", "add", testfile
    assert_equal "N-", eza_output.call
    system "git", "commit", "-m", "Initial commit"
    assert_equal "--", eza_output.call

    require "utils/linkage"
    library = dep("libgit2").opt_lib/shared_library("libgit2")
    assert Utils.binary_linked_to_library?(bin/"eza", library),
           "No linkage with #{library.basename}! Cargo is likely using a vendored version."
  end
end
