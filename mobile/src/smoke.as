// The smoke of badly damaged units and buildings: a puff every other frame, a little larger than the original's puff every
// frame, which was up to 40 more clips to draw for every one of them. None is made while its unit is out of sight.
var c = 0;
var t = 0;
onEnterFrame = function()
{
   t = 1 - t;
   if(t || !this._parent._parent._parent._visible)
   {
      return undefined;
   }
   c = (c + 1) % 11;
   var p = this.attachMovie("puff","puff" + c,c);
   p._x = random(30) - 15;
   p._y = random(15) - 8;
   p._xscale = random(50) + 65;
   p._yscale = random(50) + 65;
   p._rotation = random(40) - 20;
   p._alpha = random(40) + 60;
};
