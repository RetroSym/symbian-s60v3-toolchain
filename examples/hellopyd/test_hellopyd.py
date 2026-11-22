# Run on the phone (PyS60 1.4.5) after installing hellopyd.pyd to C:\sys\bin
# inside a .sis (ensymble --extrasdir), or with a py2sis app that bundles it.
import hellopyd
print hellopyd.hello()
print "2 + 3 =", hellopyd.add(2, 3)
print "ticks:", hellopyd.ticks()
