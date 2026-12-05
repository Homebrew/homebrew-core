class Liquidsoap < Formula
  desc "Audio and video streaming language"
  homepage "https://www.liquidsoap.info"
  license "GPL-2.0-or-later"
  head "https://github.com/savonet/liquidsoap.git", branch: "main"

  stable do
    url "https://github.com/savonet/liquidsoap-release-assets/releases/download/v2.4.7/liquidsoap-2.4.7.tar.gz"
    sha256 "886a5fdc796b56147a0ee580611577d295fe6b182774b1b994d8245ccc1c4b0e"

    # Remove bytes compat library reference (part of stdlib since OCaml 4.07)
    patch do
      url "https://github.com/savonet/liquidsoap/commit/2811ecc5848e02419c7d5c56fe7eb6d89af5b955.patch?full_index=1"
      sha256 "7dc9d38926c3ad35ec5d5b69a1ddae54e82cd1b264eb379228176896f0b48453"
      type :backport
      resolves "https://github.com/savonet/liquidsoap/pull/5239"
    end
  end

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "3dff4e4a59eae8a46a98e09d9c398cd1168ebb1eceee8c6a94de24dc70ec288f"
    sha256 arm64_golden_gate: "baf8712fcea43c9bf3e382f66cc8c65fc40a0a04beca1f16deeac0b7f5041ace"
    sha256 arm64_tahoe:       "6f2b0221d8245ba7505767a715b416c0237e6c1d18b5f1856825da855981e5b8"
    sha256 arm64_sequoia:     "e665788de5b2fdc2bac6ef60cafe554cc73599b70e16c6b299bccf8e7fec4670"
    sha256 arm64_linux:       "194bd23174e8e09bbc71c568ce224fe9fae0027701dc6a729be57569d3e1bc4a"
    sha256 x86_64_linux:      "fc1a1a90b852f0d252c78e9e1b86a90b4f609fcb08e3cf31bc6c09cb21df9abc"
  end

  depends_on "ocaml" => :build
  depends_on "opam" => :build
  depends_on "pkgconf" => :build
  depends_on "ffmpeg"

  uses_from_macos "curl"

  allow_network_access! :build

  def install
    # opam install prompts "Proceed? [Y/n]"; Homebrew's build has no tty to
    # answer it, so without this the build hangs forever.
    ENV["OPAMYES"] = "1"

    # Build as a release, not a dev snapshot.
    ENV["IS_SNAPSHOT"] = "false"

    # opam defaults its root to $HOME/.opam; pin it into the build tree so the
    # camomile copy step below can locate the switch.
    ENV["OPAMROOT"] = buildpath/".opam"

    # liquidsoap bakes the location of its runtime files into the binary. The
    # default target uses system paths (e.g. /usr/share) that don't exist in a
    # Homebrew install; the posix target lets us point them inside the keg.
    #   LIBS_DIR     - the stdlib; if wrong, liquidsoap can't start (no stdlib.liq)
    #   CAMOMILE_DIR - the Unicode data; if wrong, it's missing from the install
    # The test block checks both stay correct.
    ENV["LIQUIDSOAP_BUILD_TARGET"] = "posix"
    ENV["LIQUIDSOAP_LIBS_DIR"] = pkgshare/"libs"
    ENV["LIQUIDSOAP_CAMOMILE_DIR"] = pkgshare/"camomile"

    system "opam", "init", "--compiler=ocaml-system", "--disable-sandboxing", "--no-setup"

    system "opam", "install", "--deps-only", "--no-depexts",
           "./opam/liquidsoap.opam", "./opam/liquidsoap-lang.opam"

    # OCaml ffmpeg bindings; the depends_on "ffmpeg" provides the C libraries.
    # TODO: Drop liquidsoap.opam's upper bound when the release includes
    # https://github.com/savonet/liquidsoap/pull/5166.
    system "opam", "install", "ffmpeg<1.4.0", "--no-depexts"

    system "opam", "exec", "--", "dune", "build", "-p", "liquidsoap,liquidsoap-lang"
    system "opam", "exec", "--", "dune", "install", "-p", "liquidsoap,liquidsoap-lang",
           "--prefix", prefix

    man1.install Dir[prefix/"man/man1/*"]
    rm_r(prefix/"man")

    # Move stdlib libs to where the binary expects them (share/liquidsoap/)
    (pkgshare/"libs").install Dir[share/"liquidsoap-lang/libs/*"]
    rm_r(share/"liquidsoap-lang")

    # Copy camomile unicode data from opam switch
    camomile_share = Pathname.glob(buildpath/".opam/ocaml-system/share/camomile").first
    (pkgshare/"camomile").install Dir[camomile_share/"*"] if camomile_share&.exist?
  end

  test do
    # stdlib loads and the audio pipeline runs (exercises the posix target and
    # the relocated stdlib at LIQUIDSOAP_LIBS_DIR).
    output = shell_output("#{bin}/liquidsoap 'thread.run(delay=2., shutdown) " \
                          "output.file(%wav, fallible=true, " \
                          "\"#{testpath}/sine.wav\", sine(duration=1.))' 2>&1")
    assert_path_exists testpath/"sine.wav"
    assert_match "audio=pcm(stereo)", output

    # Release build, not a "+dev" snapshot (IS_SNAPSHOT=false).
    assert_equal "Liquidsoap #{version}",
                 shell_output("#{bin}/liquidsoap --version").lines.first.strip

    # The posix target must bake the stdlib and Unicode-data paths inside the
    # prefix, not FHS defaults like /usr/share (guards LIBS_DIR and CAMOMILE_DIR).
    config = shell_output("#{bin}/liquidsoap --build-config")
    assert_match "#{pkgshare}/libs", config
    assert_match "#{pkgshare}/camomile", config
  end
end
