class Zigmod < Formula
  desc "Package manager for the Zig programming language"
  homepage "https://nektro.github.io/zigmod/"
  url "https://github.com/nektro/zigmod/archive/refs/tags/r108.tar.gz"
  version "r108"
  sha256 "fdf2cd806c810858aedc9bb36d3ca055f5664c52966800154b0def18f9dafe7c"
  license "MIT"
  version_scheme 1

  livecheck do
    url :stable
    regex(/^(r\d+)$/i)
  end

  bottle do
    manifest_sha256 "6a165a9291b5be2cc5f8655ad56a4fe53d9951ea3d5c07ada3e796168ee8ec6d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "01c307610766390ff554a5963cb2b28d9202cb1d6b2f907c366fd50a17884531"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "094ee70ac4800a172d93ccfedaf9ccc8298f91c444aac417565b6ef345c3f0aa"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "abc524cb6249b4ad16dd0a075f5533df69316bdf3e4db3d74f932f14364c9ece"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "8d50ae042edb8ee6387d910a42db667f7359b67dad181c59934e36321b89c603"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "edd926ff1fabbc44b9919a7765283b4713f49253c357f7a714a6a63afc2cae58"
  end

  depends_on "git" => :build # `zig build fetch` runs `git clone --revision` (git 2.49+)
  depends_on "zig"

  deny_network_access!

  def fetch
    system "zig", "build", "fetch", "-Dtag=#{version}"
  end

  def install
    args = %W[
      -Dtag=#{version}
      -Dstrip=true
    ]

    system "zig", "build", *args, *std_zig_args
  end

  test do
    (testpath/"dependency/src").mkpath
    (testpath/"dependency/zigmod.yml").write <<~YAML
      id: 8w9skd2bi3x7vh6z6xcu3taaz1tww2ghbjt5p1e9fyj1pgsu
      name: zigmod-test-dependency
      main: src/lib.zig
      license: MIT
      description: Test zig.mod dependency
      min_zig_version: 0.11.0
      min_zigmod_version: #{version}
      dependencies:
    YAML
    (testpath/"dependency/src/lib.zig").write <<~ZIG
      pub fn message() []const u8 {
        return "Hello from zigmod dependency!";
      }
    ZIG
    system "git", "-C", testpath/"dependency", "init"
    system "git", "-C", testpath/"dependency", "add", "."
    system "git", "-C", testpath/"dependency", "-c", "user.name=Homebrew",
                  "-c", "user.email=brew@test-bot.local", "commit", "-m", "init"

    (testpath/"zigmod.yml").write <<~YAML
      id: 89ujp8gq842x6mzok8feypwze138n2d96zpugw44hcq7406r
      name: zigmod
      main: src/lib.zig
      license: MIT
      description: Test zig.mod
      min_zig_version: 0.11.0
      dependencies:
        - src: git #{testpath}/dependency
    YAML

    (testpath/"src/lib.zig").write <<~ZIG
      const std = @import("std");
      pub fn main() !void {
        std.log.info("Hello, world!");
      }
    ZIG

    system bin/"zigmod", "fetch"
    assert_path_exists testpath/"deps.zig"
    assert_path_exists testpath/"zigmod.lock"

    assert_match version.to_s, shell_output("#{bin}/zigmod version")
  end
end
