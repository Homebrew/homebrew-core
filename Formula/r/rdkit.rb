class Rdkit < Formula
  desc "Open-source chemoinformatics library"
  homepage "https://rdkit.org/"
  license "BSD-3-Clause"
  revision 1
  head "https://github.com/rdkit/rdkit.git", branch: "master"

  stable do
    # NOTE: Make sure to update RPATHs if any "@rpath-referenced libraries" show up in `brew linkage`
    url "https://github.com/rdkit/rdkit/archive/refs/tags/Release_2026_09_3.tar.gz"
    sha256 "3c7c113ccd3e9196f7914d895839e23a3c937da1228b9e0c1c4b50558fe17d75"

    # Backport for ChemDraw repo update
    patch do
      url "https://github.com/rdkit/rdkit/commit/a1fef4de7b288ac50d37ea9acab93ce976681c39.patch?full_index=1"
      sha256 "6d03fdd8be75b12b35b6614d31ef902a90a9a9a3e51a1918aad1b0f85ae55f60"
      type :backport
      resolves "https://github.com/rdkit/rdkit/pull/10098"
    end
  end

  livecheck do
    url :stable
    regex(/^Release[._-](\d+(?:[._]\d+)+)$/i)
    strategy :git do |tags|
      tags.filter_map { |tag| tag[regex, 1]&.tr("_", ".") }
    end
  end

  bottle do
    manifest_sha256 "a055ada32168d5ccd217fd5604930fbbc97990ac70a826eecca53dbc4777fe23"
    sha256 cellar: :any, arm64_golden_gate: "d970ee7b2322e439513e8f8821fffd0dffc80b3c0b120f74d0a494cabb49c9af"
    sha256 cellar: :any, arm64_tahoe:       "be4397c2c61ee021d7c743699abfcb16dea9aa116f459b353c02d5bbe6de5c6f"
    sha256 cellar: :any, arm64_sequoia:     "7d0bd699791fd182948b57e702d31e33bda98c8521315bf68f06f2b06fcd0692"
    sha256 cellar: :any, arm64_linux:       "0c54733a823c0715afd5907cd3802b2e989cbf2ecaa711613fcd88870a191a96"
    sha256 cellar: :any, x86_64_linux:      "d2c91c0fe640edb05bf14cd6f66efd2ad80536353f9fc5855b4b498fef13023e"
  end

  depends_on "catch2" => :build
  depends_on "cmake" => :build
  depends_on "pkgconf" => :build
  depends_on "postgresql@17" => [:build, :test]
  depends_on "postgresql@18" => [:build, :test]
  depends_on "boost"
  depends_on "boost-python3"
  depends_on "cairo"
  depends_on "coordgen"
  depends_on "eigen" => :no_linkage
  depends_on "freetype"
  depends_on "inchi"
  depends_on "maeparser"
  depends_on "numpy"
  depends_on "py3cairo" => :no_linkage
  depends_on "python@3.15"

  uses_from_macos "expat", since: :sequoia # minimum macOS due to python

  resource "better_enums" do
    url "https://github.com/aantron/better-enums/archive/refs/tags/0.11.3.tar.gz"
    sha256 "1b1597f0aa5452b971a94ab13d8de3b59cce17d9c43c8081aa62f42b3376df96"
  end

  # Workaround for Boost.JSON 1.93.0 which no longer supports header-only
  # TODO: check on https://github.com/boostorg/json/issues/1233
  patch :DATA

  allow_network_access! :test

  def postgresqls = deps("postgresql").map(&:to_formula).sort_by(&:version)

  def cmake_args
    args = %W[
      -DCMAKE_INSTALL_RPATH=#{rpath}
      -DCMAKE_PREFIX_PATH='#{formula_opt_lib("maeparser")};#{formula_opt_lib("coordgen")}'
      -DCMAKE_REQUIRE_FIND_PACKAGE_coordgen=ON
      -DCMAKE_REQUIRE_FIND_PACKAGE_maeparser=ON
      -DCMAKE_REQUIRE_FIND_PACKAGE_Inchi=ON
      -DFETCHCONTENT_SOURCE_DIR_BETTER_ENUMS=#{buildpath}/better_enums
      -DINCHI_INCLUDE_DIR=#{formula_opt_include("inchi")}/inchi
      -DRDK_INSTALL_INTREE=OFF
      -DRDK_BUILD_SWIG_WRAPPERS=OFF
      -DRDK_BUILD_AVALON_SUPPORT=ON
      -DRDK_PGSQL_STATIC=OFF
      -DRDK_BUILD_INCHI_SUPPORT=ON
      -DRDK_BUILD_CPP_TESTS=OFF
      -DRDK_INSTALL_STATIC_LIBS=OFF
      -DRDK_BUILD_CAIRO_SUPPORT=ON
      -DRDK_BUILD_YAEHMOP_SUPPORT=ON
      -DRDK_BUILD_FREESASA_SUPPORT=ON
      -DPython3_EXECUTABLE=#{python3}
    ]
    on_macos do
      python_rpath = rpath(source: lib/Language::Python.site_packages(python3))
      python_rpaths = [python_rpath, "#{python_rpath}/..", "#{python_rpath}/../.."]
      rpath_flag = python_rpaths.map { |path| "-Wl,-rpath,#{path}" }.join(" ")
      args << "-DCMAKE_MODULE_LINKER_FLAGS=-Wl,-dead_strip_dylibs #{rpath_flag}"
      args << "-DCMAKE_SHARED_LINKER_FLAGS=-Wl,-dead_strip_dylibs"
    end
    args
  end

  def fetch
    (buildpath/"better_enums").install resource("better_enums")

    # Configure the build during fetch phase to download bundled dependencies:
    # AvalonToolkit, FreeSASA, YAeHMOP, RingDecomposerLib, pubchem_shape,
    # chemdraw and comicneue. These are checksum verified (though via MD5).
    #
    # TODO: try switching to resources. This currently requires manual resource updates
    # as we cannot use LATEST_VERSION livecheck when tags don't match formula version.
    system "cmake", "-S", ".", "-B", "build", "-DRDK_BUILD_PGSQL=OFF", *cmake_args, *std_cmake_args
  end

  def install
    odie "Too many postgresql dependencies!" if postgresqls.count > 2

    system "cmake", "--build", "build"
    system "cmake", "--install", "build"

    inreplace "Code/PgSQL/rdkit/CMakeLists.txt" do |s|
      # Prevent trying to install into pg_config-defined dirs
      s.sub! "set(PG_PKGLIBDIR \"${PG_PKGLIBDIR}", "set(PG_PKGLIBDIR \"$ENV{PG_PKGLIBDIR}"
      s.sub! "set(PG_EXTENSIONDIR \"${PG_SHAREDIR}", "set(PG_EXTENSIONDIR \"$ENV{PG_SHAREDIR}"
      # Re-use installed libraries when building modules for other PostgreSQL versions
      s.sub!(/^find_package\(PostgreSQL/, "find_package(Cairo REQUIRED)\nfind_package(rdkit REQUIRED)\n\\0")
      s.sub! 'set(pgRDKitLibs "${pgRDKitLibs}${pgRDKitLib}', 'set(pgRDKitLibs "${pgRDKitLibs}RDKit::${pgRDKitLib}'
      s.sub! ";${INCHI_LIBRARIES};", ";"
    end
    ENV["DESTDIR"] = "/" # to force creation of non-standard PostgreSQL directories

    postgresqls.each do |postgresql|
      ENV["PG_PKGLIBDIR"] = lib/postgresql.name
      ENV["PG_SHAREDIR"] = share/postgresql.name
      builddir = "build_pg#{postgresql.version.major}"

      system "cmake", "-S", ".", "-B", builddir,
                      "-DRDK_BUILD_PGSQL=ON",
                      "-DPostgreSQL_ROOT=#{postgresql.opt_prefix}",
                      "-DPostgreSQL_ADDITIONAL_VERSIONS=#{postgresql.version.major}",
                      *cmake_args, *std_cmake_args
      system "cmake", "--build", "#{builddir}/Code/PgSQL/rdkit"
      system "cmake", "--install", builddir, "--component", "pgsql"
    end
  end

  def caveats
    <<~EOS
      You may need to add RDBASE to your environment variables, e.g.
        #{Utils::Shell.export_value("RDBASE", "#{opt_share}/RDKit")}
    EOS
  end

  test do
    # Test Python module
    (testpath/"test.py").write <<~PYTHON
      from rdkit import Chem
      print(Chem.MolToSmiles(Chem.MolFromSmiles('C1=CC=CN=C1')))
    PYTHON
    assert_equal "c1ccncc1", shell_output("#{python3} test.py 2>&1").chomp

    # Test PostgreSQL extension
    ENV["LC_ALL"] = "C"
    postgresqls.each do |postgresql|
      pg_ctl = postgresql.opt_bin/"pg_ctl"
      psql = postgresql.opt_bin/"psql"
      port = free_port

      datadir = testpath/postgresql.name
      system pg_ctl, "initdb", "-D", datadir
      (datadir/"postgresql.conf").write <<~CONF, mode: "a+"

        port = #{port}
        unix_socket_directories = '#{testpath}'
      CONF
      system pg_ctl, "start", "-D", datadir, "-l", testpath/"log-#{postgresql.name}"
      begin
        system psql, "-h", testpath, "-p", port.to_s, "-c", "CREATE EXTENSION \"rdkit\";", "postgres"
      ensure
        system pg_ctl, "stop", "-D", datadir
      end
    end
  end
end

__END__
diff --git a/CMakeLists.txt b/CMakeLists.txt
index bed98c16b..3f06e1dd2 100644
--- a/CMakeLists.txt
+++ b/CMakeLists.txt
@@ -460,7 +460,7 @@ if(RDK_BUILD_BOOST_PYTHON_WRAPPERS)
   target_link_libraries(rdkit_py_base INTERFACE Python::Module)
 
 
-  find_package(Boost ${RDK_BOOST_VERSION} COMPONENTS "python${Python_VERSION_MAJOR}${Python_VERSION_MINOR}" "numpy${Python_VERSION_MAJOR}${Python_VERSION_MINOR}" REQUIRED CONFIG)
+  find_package(Boost ${RDK_BOOST_VERSION} COMPONENTS json "python${Python_VERSION_MAJOR}${Python_VERSION_MINOR}" "numpy${Python_VERSION_MAJOR}${Python_VERSION_MINOR}" REQUIRED CONFIG)
 
   target_link_libraries(rdkit_py_base INTERFACE "Boost::python${Python_VERSION_MAJOR}${Python_VERSION_MINOR}" "Boost::numpy${Python_VERSION_MAJOR}${Python_VERSION_MINOR}")
 
diff --git a/Code/GraphMol/MolInterchange/CMakeLists.txt b/Code/GraphMol/MolInterchange/CMakeLists.txt
index 335935543..b41fb4dfd 100644
--- a/Code/GraphMol/MolInterchange/CMakeLists.txt
+++ b/Code/GraphMol/MolInterchange/CMakeLists.txt
@@ -1,7 +1,7 @@
 
 rdkit_library(MolInterchange
               Parser.cpp Writer.cpp
-              LINK_LIBRARIES GraphMol)
+              LINK_LIBRARIES GraphMol Boost::json)
 target_compile_definitions(MolInterchange PRIVATE RDKIT_MOLINTERCHANGE_BUILD)
 target_compile_definitions(MolInterchange PRIVATE BOOST_JSON_STATIC_LINK)
 
diff --git a/Code/GraphMol/MolInterchange/Parser.cpp b/Code/GraphMol/MolInterchange/Parser.cpp
index e0ca47a84..d2be2be60 100644
--- a/Code/GraphMol/MolInterchange/Parser.cpp
+++ b/Code/GraphMol/MolInterchange/Parser.cpp
@@ -39,7 +39,6 @@ using namespace Queries;
 #define BOOST_CONTAINER_NO_LIB
 #endif
 #include <boost/json.hpp>
-#include <boost/json/src.hpp>  // only include this once in the project!
 #include <RDGeneral/BoostEndInclude.h>
 namespace bj = boost::json;
 
diff --git a/rdkit-config.cmake.in b/rdkit-config.cmake.in
index 0e716fcf4..c0a4fbb75 100644
--- a/rdkit-config.cmake.in
+++ b/rdkit-config.cmake.in
@@ -23,7 +23,7 @@ set(RDKit_HAS_STRUCTCHECKER_SUPPORT @RDK_BUILD_STRUCTCHECKER_SUPPORT@)
 set(RDKit_USE_OPTIMIZED_POPCNT @RDK_OPTIMIZE_POPCNT@)
 set(RDKit_USE_STRICT_ROTOR_DEFINITION @RDK_USE_STRICT_ROTOR_DEFINITION@)
 set(RDKit_USE_BOOST_VERSION @Boost_VERSION_STRING@)
-set(RDKit_USE_BOOST_COMPONENTS headers)
+set(RDKit_USE_BOOST_COMPONENTS headers json)
 set(RDKit_USE_BOOST_IOSTREAMS @RDK_USE_BOOST_IOSTREAMS@)
 if (RDKit_USE_BOOST_IOSTREAMS)
     set(RDKit_USE_BOOST_COMPONENTS ${RDKit_USE_BOOST_COMPONENTS} iostreams)
