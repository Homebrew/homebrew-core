class Anyzig < Formula
  desc "Universal zig executable that runs any version of zig"
  homepage "https://github.com/marler8997/anyzig"
  url "https://github.com/marler8997/anyzig/archive/refs/tags/v2026_12_29.tar.gz"
  sha256 "796b721992e418a61679b116eb2a4e3d26fed51a9e87fb25a320a138a20d76f7"
  license "MIT"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:[._]\d+)+)$/i)
    strategy :git do |tags, regex|
      tags.filter_map { |tag| tag[regex, 1]&.tr("_", ".") }
    end
  end

  bottle do
    manifest_sha256 "87d6443c56565f39ae1d48dcb9eb176f0b852d64f2bb9ba52907ab7e921e18de"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a20407d2264df6aea63351cdef0abe80071203b4994e14a0415f97b64f88ccc5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "99dc344358e61da748bee33f3ad0f1b2f9e6cff02cef9c169b84ec5126227798"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ca28f8dfa4400640ed1b286311e0264284f41137955e6e34b8cfe571cb569138"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "2fccd873be1687fbf1101c407dd69f3d0f8255d16a3feba39a8a185d1d7b2e76"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "c6a43df1feec40c0ffbf8dc8feb0141f36b76977cb0c52119549077f435df0a2"
  end

  keg_only "it conflicts with zig"

  depends_on "zig" => :build

  deny_network_access!

  def fetch
    system "zig", "build", "--fetch=all"
  end

  def install
    # zig-patch preserves the read-only permissions of Homebrew's Zig standard library.
    cp_r formula_opt_lib("zig")/"zig", buildpath/"zig-lib"
    chmod_R "u+w", buildpath/"zig-lib"
    ENV["ZIG_LIB_DIR"] = buildpath/"zig-lib"

    archive_version = version.to_s.tr(".", "_")
    args = %W[-Dforce-version=v#{archive_version}]
    system "zig", "build", *args, *std_zig_args
  end

  test do
    archive_version = version.to_s.tr(".", "_")
    assert_match "v#{archive_version}", shell_output("#{bin}/zig any version").strip
    system bin/"zig", "any", "list-installed"
  end
end
