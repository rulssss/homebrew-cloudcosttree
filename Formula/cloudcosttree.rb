class Cloudcosttree < Formula
  desc "Estimate AWS infrastructure costs in a hierarchical tree before you apply"
  homepage "https://cloudcosttree.com"
  # version is inferred from the release URL below (redundant to also set it
  # explicitly, per `brew audit`). :cannot_represent is Homebrew's own
  # documented way to mark a license no single SPDX id describes: the
  # official binary is the Apache-2.0 open-source core plus proprietary
  # CloudCostTree Roots features; see
  # https://github.com/rulssss/cloudcosttree/blob/main/LICENSE
  license :cannot_represent

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.46/cloudcosttree-darwin-arm64"
      sha256 "0fefc4e763c0d7df7f37bd3273dd647cf74b16fa337930134b6f4402efc66e20"
    else
      url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.46/cloudcosttree-darwin-amd64"
      sha256 "fd55142ecd1c42b478c82939608c620b30a2441ede975772adccf05ac7a5a039"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.46/cloudcosttree-linux-arm64"
      sha256 "9997431c3fe02d5d29fd93d37831849a6e765728a5ebb2a2bd4c3562de1e194e"
    else
      url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.46/cloudcosttree-linux-amd64"
      sha256 "eb30599b719f6877fdde3ab876ba2f90a4b0f08ec46972dd8400f3aa422979cb"
    end
  end

  # The bundled price catalog (see the main repo's README: "data/prices.json
  # travels with it, so a plain analyze/tree/diff run needs no AWS account").
  # Installed at bin/data/prices.json, alongside the binary -- DefaultPricesPath
  # (pkg/cost/catalog.go) checks <dir of the running executable>/data/prices.json
  # as its second-priority lookup, and Go's os.Executable() resolves through
  # Homebrew's opt/bin symlink to the real Cellar path, confirmed by testing
  # this exact layout locally before publishing. `brew audit` flags this as
  # "non-executable file in bin" -- a deliberate exception, not an oversight:
  # moving prices.json to the "correct" pkgshare location would mean the
  # binary can't find it without a wrapper script or an explicit --prices
  # flag on every invocation, defeating the whole "just works out of the
  # box" point of bundling it. This is a personal tap, not a homebrew-core
  # submission, so this style warning doesn't block anything.
  resource "prices" do
    url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.46/prices.json"
    sha256 "961c35ecaddb898724d0a14935650e7a26625d4e3de8cd8c483af2d9260f92a4"
  end

  def install
    bin.install Dir["cloudcosttree-*"].first => "cloudcosttree"
    resource("prices").stage do
      (bin/"data").install "prices.json"
    end
  end

  test do
    system "#{bin}/cloudcosttree", "--help"
  end
end
