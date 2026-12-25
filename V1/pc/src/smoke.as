// The smoke of badly damaged units and buildings, as in the original, but not while its unit is out of sight.
var c = 0;
onEnterFrame = function()
{
   if(!this._parent._parent._parent._visible)
   {
      return undefined;
   }
   c = (c + 1) % 21;
   var p = this.attachMovie("puff","puff" + c,c);
   p._x = random(30) - 15;
   p._y = random(15) - 8;
   p._xscale = random(50) + 50;
   p._yscale = random(50) + 50;
   p._rotation = random(40) - 20;
   p._alpha = random(50) + 50;
};
