#!/usr/bin/env python3
#
# Copyright (c) 2004-2026 Joris J.C. Remmers
# SPDX-License-Identifier: MIT
#
# Writes a Dawn input file (.dat) with a rectangular mesh of crossed
# linear triangles (four triangles per cell, around a centre node) for
# the discrete dislocation model SmallStrainDisloc.
#
# The file contains the node groups left, right, bottom, top and the
# node table "prescribedDisplacements" for one of the loadings
#
#   tension : dx = -u on left, dx = +u on right, dy = 0 at the bottom
#             left corner (the old "dislsmall" set-up)
#   shear   : dx = dy = 0 on bottom, dx = u and dy = 0 on top
#
# Usage:
#
#   python3 makemesh.py out.dat x0 y0 lx ly nx ny tension|shear u

import sys


def write_mesh ( fname , x0 , y0 , lx , ly , nx , ny , load , u ) :

  hx = lx / nx
  hy = ly / ny

  coords = []
  corner = {}
  centre = {}

  for j in range( ny + 1 ) :
    for i in range( nx + 1 ) :
      coords.append( ( x0 + i * hx , y0 + j * hy ) )
      corner[ ( i , j ) ] = len( coords )

  for j in range( ny ) :
    for i in range( nx ) :
      coords.append( ( x0 + ( i + 0.5 ) * hx , y0 + ( j + 0.5 ) * hy ) )
      centre[ ( i , j ) ] = len( coords )

  # Four counter-clockwise triangles per cell.

  elems = []

  for j in range( ny ) :
    for i in range( nx ) :
      c  = centre[ ( i , j ) ]
      n0 = corner[ ( i     , j     ) ]
      n1 = corner[ ( i + 1 , j     ) ]
      n2 = corner[ ( i + 1 , j + 1 ) ]
      n3 = corner[ ( i     , j + 1 ) ]
      elems += [ ( n0 , n1 , c ) , ( n1 , n2 , c ) ,
                 ( n2 , n3 , c ) , ( n3 , n0 , c ) ]

  left   = [ corner[ ( 0  , j ) ] for j in range( ny + 1 ) ]
  right  = [ corner[ ( nx , j ) ] for j in range( ny + 1 ) ]
  bottom = [ corner[ ( i  , 0 ) ] for i in range( nx + 1 ) ]
  top    = [ corner[ ( i  , ny ) ] for i in range( nx + 1 ) ]

  with open( fname , 'w' ) as f :

    f.write( '<Nodes>\n\n' )
    for k , ( x , y ) in enumerate( coords ) :
      f.write( '  %5d  %16.9e  %16.9e ;\n' % ( k + 1 , x , y ) )
    f.write( '\n</Nodes>\n\n<Elements>\n\n' )
    for k , e in enumerate( elems ) :
      f.write( '  %5d  %5d %5d %5d ;\n' % ( k + 1 , e[0] , e[1] , e[2] ) )
    f.write( '\n</Elements>\n\n' )

    for name , group in [ ( 'left' , left ) , ( 'right' , right ) ,
                          ( 'bottom' , bottom ) , ( 'top' , top ) ] :
      f.write( '<NodeGroup name = "%s">\n\n  { %s }\n\n</NodeGroup>\n\n'
               % ( name , ', '.join( str( n ) for n in group ) ) )

    f.write( '<NodeTable name = "prescribedDisplacements">\n\n' )

    if load == 'tension' :
      f.write( '  <Section columns = "dx">\n\n' )
      f.write( '    left   %g\n    right  %g\n\n' % ( -u , u ) )
      f.write( '  </Section>\n\n  <Section columns = "dy">\n\n' )
      f.write( '    %d  0.0\n\n  </Section>\n\n' % left[0] )
    elif load == 'shear' :
      f.write( '  <Section columns = "dx">\n\n' )
      f.write( '    bottom 0.0\n    top    %g\n\n' % u )
      f.write( '  </Section>\n\n  <Section columns = "dy">\n\n' )
      f.write( '    bottom 0.0\n    top    0.0\n\n  </Section>\n\n' )
    else :
      raise ValueError( 'unknown loading: ' + load )

    f.write( '</NodeTable>\n' )


if __name__ == '__main__' :

  if len( sys.argv ) != 10 :
    print( __doc__ if __doc__ else '' )
    print( 'usage: makemesh.py out.dat x0 y0 lx ly nx ny tension|shear u' )
    sys.exit( 1 )

  a = sys.argv
  write_mesh( a[1] , float( a[2] ) , float( a[3] ) , float( a[4] ) ,
              float( a[5] ) , int( a[6] ) , int( a[7] ) , a[8] ,
              float( a[9] ) )
